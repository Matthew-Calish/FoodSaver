import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../add&edit/add&edit_food_screen.dart';
import '../add&edit/food_adding_session_viewmodel.dart';
import 'detection.dart';
import 'detection_service.dart';
import 'label_mapping.dart';

class LiveDetectionViewModel extends ChangeNotifier with WidgetsBindingObserver {
  LiveDetectionViewModel(this._detectionService, this._sessionVM);

  final DetectionService _detectionService;
  final FoodAddingSessionViewModel _sessionVM;

  // Stałe
  static const double _minConfidence = 0.45; // próg dla przycisku "Zatwierdź" (zbliżony do progu rysowania ramki)
  static const int _sameDetectionsNeeded = 2; // 2 kolejne klatki wystarczą do uznania detekcji za stabilną
  static const Duration _detectionInterval = Duration(milliseconds: 80); // ~12 FPS inferencji
  static const Duration _stableHoldDuration = Duration(
    milliseconds: 1200,
  ); // podtrzymuje aktywny przycisk przy chwilowym drgnięciu dłoni podczas klikania
  static const Duration _cooldownAfterConfirmedDetection = Duration(
    milliseconds: 800,
  ); // czas, który musi upłynąć przed rozpoczęciem nowej detekcji

  // Zmienne globalne dla UI
  CameraController? camController;
  List<Detection> detections = const [];
  Detection? stableDetection;
  bool isCameraViewReady = false;
  String? error;
  String? toast;

  bool get canConfirmDetection => stableDetection != null && !_isConfirmingDetection;
  int get confirmedDetectionCount => _sessionVM.count;

  // Zmienne lokalne
  bool _isDetecting = false;
  bool _isConfirmingDetection = false;
  bool _isCameraInitializing = false;
  bool _isDisposed = false;

  DateTime _lastFrameTime = DateTime(0);
  DateTime _cooldownUntil = DateTime(0);
  DateTime _stableHoldUntil = DateTime(0);

  String? _candidate;
  int _streak = 0;
  Timer? _toastTimer;

  /// Inicjalizacja obiektu LiveDetectionViewModel
  Future<void> init() async {
    // Dodanie obserwera stanu aplikacji
    WidgetsBinding.instance.addObserver(this);

    // Uruchomienie kamery
    await _startCamera();
  }

  Future<void> retry() => _startCamera();

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  /// Uruchomienie kamery. Zwraca info o ewentualnym błędzie.
  Future<void> _startCamera() async {
    if (_isCameraInitializing || _isDisposed || camController != null) return;

    // Rozpoczęcie inicjalizacji kamery
    _isCameraInitializing = true;
    error = null;
    _notify();

    try {
      // Załadowanie modelu
      if (!_detectionService.isModelLoaded) await _detectionService.loadModel();

      // Pobranie i wybranie kamery
      final cams = await availableCameras();
      if (cams.isEmpty) {
        throw CameraException('no_camera', 'Brak dostępnej kamery.');
      }
      final cam = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);

      // Utworzenie kontrolera i zainicjalizowanie go
      final camController = CameraController(
        cam,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.yuv420 : ImageFormatGroup.bgra8888,
      );
      await camController.initialize();
      await camController.lockCaptureOrientation(DeviceOrientation.portraitUp);

      // Upewnienie się, że kamera startuje bez przybliżenia cyfrowego (1.0x lub mniej jeśli dostępny szerszy kąt)
      try {
        final minZoom = await camController.getMinZoomLevel();
        final maxZoom = await camController.getMaxZoomLevel();
        await camController.setZoomLevel(1.0.clamp(minZoom, maxZoom));
      } catch (_) {}

      // Zabezpieczenie przed działaniem kamery w tle gdy użytkownik wyjdzie z apki podczas inicjalizacji kamery
      if (_isDisposed ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused) {
        await camController.dispose();
        return;
      }

      // Przypisanie zainicjalizowanego kontrolera oraz rozpoczęcie przesyłania obrazu
      this.camController = camController;
      await camController.startImageStream(_onFrameDetect);

      isCameraViewReady = true;
    } on CameraException catch (e) {
      error = e.code == 'CameraAccessDenied' || e.code == 'CameraAccessDeniedWithoutPrompt'
          ? 'Brak dostępu do kamery. Włącz uprawnienie w ustawieniach telefonu '
                'albo dodaj produkty ręcznie.'
          : 'Nie udało się uruchomić kamery: ${e.description ?? e.code}';
    } catch (e) {
      error = 'Nie udało się uruchomić detekcji: $e';
    } finally {
      _isCameraInitializing = false;
      _notify();
    }
  }

  /// Zatrzymanie kamery
  Future<void> _stopCamera() async {
    final camController = this.camController;

    // Jeżeli kontrolera nie ma, nie trzeba nic robić
    if (camController == null) return;

    // Reset
    this.camController = null;
    isCameraViewReady = false;
    detections = const [];
    stableDetection = null;
    _stableHoldUntil = DateTime(0);
    _candidate = null;
    _streak = 0;

    _notify();

    try {
      // Jeżeli przesyłą obraz to zakończ
      if (camController.value.isStreamingImages) await camController.stopImageStream();
    } catch (_) {}

    try {
      // Usuń
      await camController.dispose();
    } catch (_) {}
  }

  /// Funkcja wywołująca się przy zmianie stanu aplikacji. Dzieje się to automatycznie przez dodanie obserwera w [init]
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      _startCamera();
    }
  }

  /// Funkcja wywoływana dla każdej klatki.
  /// Detekcja wykonuje się tylko co [_detectionInterval].
  Future<void> _onFrameDetect(CameraImage img) async {
    // Jeżeli coś robi to zwraca
    if (_isDetecting || _isConfirmingDetection || _isDisposed) return;

    // Jeżeli ostatnia klatka była mniej niż minFrameInterval temu to zwraca
    final now = DateTime.now();
    if (now.difference(_lastFrameTime) < _detectionInterval) return;

    // Jeżeli z jakiegoś powodu kontroler nie istnieje to zwraca
    final camCon = camController;
    if (camCon == null) return;

    // Rozpoczęcie logiki
    _isDetecting = true;
    _lastFrameTime = now;

    // Przetwarzanie obrazu dla tej klatki
    try {
      final detectionResults = await _detectionService.detect(img, camCon.description.sensorOrientation);

      if (_isDisposed || camController == null) return;

      // Przekazanie wyników
      detections = detectionResults;
      _isAnyDetectionStable(detectionResults);

      _notify();
    } catch (e) {
      debugPrint('Detection error: $e');
    } finally {
      _isDetecting = false;
    }
  }

  /// Sprawdza czy któraś z detekcji jest stabilna.
  void _isAnyDetectionStable(List<Detection> detectionResults) {
    final now = DateTime.now();
    if (now.isBefore(_cooldownUntil)) {
      _candidate = null;
      _streak = 0;
      stableDetection = null;
      return;
    }

    Detection? best;

    // Wybranie najlepszej z detekcji, która spełnia kryterium progu
    for (final d in detectionResults) {
      if (d.confidence < _minConfidence) continue;
      if (best == null || d.confidence > best.confidence) best = d;
    }

    // Przy chwilowym braku detekcji podtrzymaj ostatni stabilny wynik przez krótki czas,
    // żeby przycisk nie gasł w momencie sięgania kciukiem.
    if (best == null) {
      _candidate = null;
      _streak = 0;
      if (stableDetection != null && now.isAfter(_stableHoldUntil)) {
        stableDetection = null;
      }
      return;
    }

    if (best.label == _candidate) {
      _streak++;
    } else {
      _candidate = best.label;
      _streak = 1;
    }

    if (_streak >= _sameDetectionsNeeded ||
        (stableDetection != null && stableDetection!.label == best.label)) {
      stableDetection = best;
      _stableHoldUntil = now.add(_stableHoldDuration);
    } else if (stableDetection != null && now.isAfter(_stableHoldUntil)) {
      stableDetection = null;
    }
  }

  /// Zatwierdza aktualnie stabilnie wykryty produkt: robi zdjęcie i dodaje draft do sesji.
  Future<void> confirmDetection() async {
    final detection = stableDetection;

    // Ostatnie sprawdzenie poprawności
    if (detection == null || _isConfirmingDetection) return;

    // Rozpoczęcie zatwierdzania
    _isConfirmingDetection = true;
    _notify();

    try {
      final picture = await _takePicture();

      // Mapowanie labela z modelu na polską nazwę produktu w aplikacji
      final name = mapLabelToName(detection.label);

      // Dodanie wykrytego produktu do sesji dodawania produktów
      _sessionVM.addDetected(name: name, label: detection.label, confidence: detection.confidence, image: picture);

      // Reset wyników detekcji
      _cooldownUntil = DateTime.now().add(_cooldownAfterConfirmedDetection);
      _stableHoldUntil = DateTime(0);
      stableDetection = null;
      _candidate = null;
      _streak = 0;

      _showToast('Dodano: $name');
    } catch (e) {
      debugPrint('Confirm error: $e');
      _showToast('Nie udało się zrobić zdjęcia, spróbuj ponownie');
    } finally {
      _isConfirmingDetection = false;
      _notify();
    }
  }

  /// Wstrzymuje stream aby zrobić zdjęcie i je zwrócić. Finalnie wznawia stream.
  Future<File> _takePicture() async {
    final camCon = camController!;

    // Zatrzymanie streamu obrazu
    if (camCon.value.isStreamingImages) await camCon.stopImageStream();

    // Zrobienie zdjęcia
    try {
      final picture = await camCon.takePicture();
      return File(picture.path);
    } finally {
      if (!_isDisposed && camController == camCon && camCon.value.isInitialized) {
        await camCon.startImageStream(_onFrameDetect);
      }
    }
  }

  void _showToast(String text) {
    toast = text;

    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 2), () {
      toast = null;
      _notify();
    });
  }

  /// Nawigacja do AddEditFoodScreen. Zwalnia kamerę i jej ViewModel.
  void goToFoodAddingScreen(BuildContext context) {
    final sessionVM = context.read<FoodAddingSessionViewModel>();
    if (!sessionVM.hasDrafts) sessionVM.addEmptyDraft(); // sztuczne dodanie draftu w przypadku gdy nie było detekcji

    // przechodzi do AddEditFoodScreen
    // pushReplacement żeby zwolnić kamerę i jej ViewModel
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AddEditFoodScreen()));
  }

  @override
  void dispose() {
    _isDisposed = true;
    _toastTimer?.cancel();

    // Zdjęcie obserwera stanu
    WidgetsBinding.instance.removeObserver(this);

    // Usunięcie kontrolera
    final camCon = camController;
    camController = null;

    if (camCon != null) {
      () async {
        try {
          // Zakończenie przesyłania obrazów jeżeli trwa
          if (camCon.value.isStreamingImages) await camCon.stopImageStream();
        } catch (_) {}

        try {
          // Usuń
          await camCon.dispose();
        } catch (_) {}
      }();
    }

    // Usunięcie serwisu
    _detectionService.dispose();
    super.dispose();
  }
}
