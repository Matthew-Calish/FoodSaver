import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../add&edit/add&edit_food_screen.dart';
import '../add&edit/food_adding_session_viewmodel.dart';
import 'detection.dart';
import 'detector_service.dart';
import '../../common/foodPresets.dart';
import 'label_mapping.dart';

class LiveDetectionViewModel extends ChangeNotifier with WidgetsBindingObserver {
  LiveDetectionViewModel(this._detectorService, this._sessionVM);

  final DetectorService _detectorService;
  final FoodAddingSessionViewModel _sessionVM;

  // ---- parametry ----
  static const double _minConfidence = 0.60; // próg dla przycisku "Zatwierdź"
  static const int _framesNeeded = 3; // tyle klatek z rzędu ta sama klasa
  static const Duration _minInterval = Duration(milliseconds: 80); // ~12 FPS inferencji
  static const Duration _cooldown = Duration(milliseconds: 1500);

  // ---- stan widoczny dla UI ----
  CameraController? controller;
  List<Detection> detections = const [];
  Detection? stableDetection;
  bool isReady = false;
  String? error;
  String? toast;

  bool get canConfirmDetection => stableDetection != null && !_confirming;
  int get confirmedDetectionCount => _sessionVM.count;

  // ---- stan wewnętrzny ----
  bool _busy = false;
  bool _confirming = false;
  bool _initializing = false;
  bool _disposed = false;
  DateTime _lastRun = DateTime(0);
  DateTime _cooldownUntil = DateTime(0);
  String? _candidate;
  int _streak = 0;
  Timer? _toastTimer;

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    await _startCamera();
  }

  Future<void> retry() => _startCamera();

  Future<void> _startCamera() async {
    if (_initializing || _disposed || controller != null) return;
    _initializing = true;
    error = null;
    _notify();

    try {
      if (!_detectorService.isLoaded) await _detectorService.load();

      final cams = await availableCameras();
      if (cams.isEmpty) {
        throw CameraException('no_camera', 'Brak dostępnej kamery.');
      }
      final cam = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);

      final c = CameraController(
        cam,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.yuv420 : ImageFormatGroup.bgra8888,
      );
      await c.initialize();
      await c.lockCaptureOrientation(DeviceOrientation.portraitUp);

      if (_disposed) {
        await c.dispose();
        return;
      }

      controller = c;
      await c.startImageStream(_onFrame);
      isReady = true;
    } on CameraException catch (e) {
      error = e.code == 'CameraAccessDenied' || e.code == 'CameraAccessDeniedWithoutPrompt'
          ? 'Brak dostępu do kamery. Włącz uprawnienie w ustawieniach telefonu '
                'albo dodaj produkty ręcznie.'
          : 'Nie udało się uruchomić kamery: ${e.description ?? e.code}';
    } catch (e) {
      error = 'Nie udało się uruchomić detekcji: $e';
    } finally {
      _initializing = false;
      _notify();
    }
  }

  Future<void> _stopCamera() async {
    final c = controller;
    if (c == null) return;
    controller = null;
    isReady = false;
    detections = const [];
    stableDetection = null;
    _candidate = null;
    _streak = 0;
    _notify();

    try {
      if (c.value.isStreamingImages) await c.stopImageStream();
    } catch (_) {}
    try {
      await c.dispose();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      _startCamera();
    }
  }

  Future<void> _onFrame(CameraImage img) async {
    if (_busy || _confirming || _disposed) return;
    final now = DateTime.now();
    if (now.difference(_lastRun) < _minInterval) return;

    final c = controller;
    if (c == null) return;

    _busy = true;
    _lastRun = now;
    try {
      final result = await _detectorService.detect(img, c.description.sensorOrientation);
      if (_disposed || controller == null) return;
      detections = result;
      _updateStability(result);
      _notify();
    } catch (e) {
      debugPrint('Detection error: $e');
    } finally {
      _busy = false;
    }
  }

  void _updateStability(List<Detection> dets) {
    Detection? best;
    for (final d in dets) {
      if (d.confidence < _minConfidence) continue;
      if (best == null || d.confidence > best.confidence) best = d;
    }

    if (best == null || DateTime.now().isBefore(_cooldownUntil)) {
      _candidate = null;
      _streak = 0;
      stableDetection = null;
      return;
    }

    if (best.label == _candidate) {
      _streak++;
    } else {
      _candidate = best.label;
      _streak = 1;
    }
    stableDetection = _streak >= _framesNeeded ? best : null;
  }

  /// Zatwierdza aktualnie wykryty produkt: robi zdjęcie i dodaje szkic do sesji.
  Future<void> confirmDetection() async {
    final det = stableDetection;
    if (det == null || _confirming) return;

    _confirming = true;
    _notify();

    try {
      final shot = await _takeSnapshot();

      final mapped = mapLabelToName(det.label);
      final preset = FoodPreset.match(mapped);
      final name = preset?.name ?? mapped;

      _sessionVM.addDetected(name: name, label: det.label, confidence: det.confidence, image: shot);

      _cooldownUntil = DateTime.now().add(_cooldown);
      stableDetection = null;
      _candidate = null;
      _streak = 0;
      _showToast('Dodano: $name');
    } catch (e) {
      debugPrint('Confirm error: $e');
      _showToast('Nie udało się zrobić zdjęcia, spróbuj ponownie');
    } finally {
      _confirming = false;
      _notify();
    }
  }

  Future<File> _takeSnapshot() async {
    final c = controller!;
    if (c.value.isStreamingImages) await c.stopImageStream();
    try {
      final shot = await c.takePicture();
      return File(shot.path);
    } finally {
      if (!_disposed && controller == c && c.value.isInitialized) {
        await c.startImageStream(_onFrame);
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

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void goToFoodAddingScreen(BuildContext context) {
    final sessionVM = context.read<FoodAddingSessionViewModel>();
    if (!sessionVM.hasDrafts) sessionVM.addEmptyDraft(); // case gdy nie wykonano żadnej detekcji

    // przechodzi do AddEditFoodScreen
    // pushReplacement żeby zwolnić kamerę i jej ViewModel
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AddEditFoodScreen()));
  }

  @override
  void dispose() {
    _disposed = true;
    _toastTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);

    final c = controller;
    controller = null;
    if (c != null) {
      () async {
        try {
          if (c.value.isStreamingImages) await c.stopImageStream();
        } catch (_) {}
        try {
          await c.dispose();
        } catch (_) {}
      }();
    }

    _detectorService.dispose();
    super.dispose();
  }
}
