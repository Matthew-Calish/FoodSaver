import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/widgets.dart';
import '../add&edit/add&edit_food_screen.dart';
import '../add&edit/add_food_session_viewmodel.dart';
import 'detection.dart';
import 'detector_service.dart';
import '../add&edit/discard_dialog.dart';
import 'label_mapping.dart';
import 'liveDetection_viewmodel.dart';

class FoodLiveDetectionScreen extends StatelessWidget {
  const FoodLiveDetectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LiveDetectionViewModel(
        DetectorService(),
        c.read<AddFoodSessionViewModel>(),
      )..init(),
      child: const _LiveDetectionView(),
    );
  }
}

class _LiveDetectionView extends StatelessWidget {
  const _LiveDetectionView();

  void _goToForm(BuildContext context) {
    final session = context.read<AddFoodSessionViewModel>();
    if (!session.hasDrafts) session.addEmpty(); // "ręcznie" bez żadnych wykrytych
    // pushReplacement => kamera i jej ViewModel są zwalniane
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AddEditFoodScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<LiveDetectionViewModel>();
    final ready = context.select((LiveDetectionViewModel v) => v.isReady);
    final error = context.select((LiveDetectionViewModel v) => v.error);
    final toast = context.select((LiveDetectionViewModel v) => v.toast);
    final canConfirm = context.select((LiveDetectionViewModel v) => v.canConfirm);
    final count = context.select((LiveDetectionViewModel v) => v.confirmedCount);

    return PopScope(
      canPop: count == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await showDiscardDialog(context) && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (ready && vm.controller != null)
              _cameraLayer(vm.controller!)
            else if (error != null)
              _errorLayer(error, vm)
            else
              const Center(child: CircularProgressIndicator()),
            SafeArea(
              child: Column(
                children: [
                  _instructionBanner(),
                  if (toast != null) _toastPill(toast),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _confirmButton(vm, canConfirm),
                        const SizedBox(height: 10),
                        _finishButton(context, count),
                        TextButton(
                          onPressed: () => _goToForm(context),
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          child: const Text('Dodaj produkty ręcznie'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmButton(LiveDetectionViewModel vm, bool canConfirm) {
    return Opacity(
      opacity: canConfirm ? 1 : 0.45,
      child: foodSaverGradientContainer(
        borderRadius: 30,
        child: FilledButton.icon(
          onPressed: canConfirm ? vm.confirmDetection : null,
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Zatwierdź produkt', style: TextStyle(fontSize: 16)),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        ),
      ),
    );
  }

  Widget _finishButton(BuildContext context, int count) {
    final enabled = count > 0;
    return OutlinedButton(
      onPressed: enabled ? () => _goToForm(context) : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white38,
        side: BorderSide(color: enabled ? Colors.white : Colors.white24),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Text(enabled
          ? 'Zakończ detekcję produktów ($count)'
          : 'Zakończ detekcję produktów'),
    );
  }

  Widget _instructionBanner() => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Postaw produkt przed obiektywem aby go wykryć',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _toastPill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green.shade700,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      );

  Widget _errorLayer(String message, LiveDetectionViewModel vm) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_outlined, color: Colors.white70, size: 56),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: vm.retry,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Spróbuj ponownie'),
              ),
            ],
          ),
        ),
      );

  /// Ekran musi być zablokowany w pionie. previewSize jest "landscape", stąd zamiana osi.
  /// Overlay rysujemy w tym samym FittedBox co podgląd, więc ramki mają te same
  /// współrzędne co obraz (nie trzeba liczyć przesunięć po przycięciu BoxFit.cover).
  Widget _cameraLayer(CameraController c) {
    final size = c.value.previewSize!;
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.height,
          height: size.width,
          child: Stack(
            children: [
              Positioned.fill(child: CameraPreview(c)),
              Positioned.fill(
                child: Selector<LiveDetectionViewModel, List<Detection>>(
                  selector: (_, v) => v.detections,
                  builder: (_, dets, __) => CustomPaint(painter: DetectionPainter(dets)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetectionPainter extends CustomPainter {
  DetectionPainter(this.detections);

  final List<Detection> detections;

  @override
  void paint(Canvas canvas, Size size) {
    final boxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.008
      ..color = Colors.greenAccent;

    for (final d in detections) {
      final b = d.boundingBox; // znormalizowany 0..1, w orientacji pionowej
      final rect = Rect.fromLTRB(
        b.left * size.width,
        b.top * size.height,
        b.right * size.width,
        b.bottom * size.height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        boxPaint,
      );

      final text = mapLabelToName(d.label);
      final tp = TextPainter(
        text: TextSpan(
          text: ' $text ${(d.confidence * 100).round()}% ',
          style: TextStyle(
            color: Colors.black,
            fontSize: size.width * 0.04,
            fontWeight: FontWeight.w700,
            backgroundColor: Colors.greenAccent,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);

      final y = rect.top - tp.height < 0 ? rect.top : rect.top - tp.height;
      tp.paint(canvas, Offset(rect.left, y));
    }
  }

  @override
  bool shouldRepaint(DetectionPainter old) => old.detections != detections;
}
