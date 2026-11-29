import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/widgets.dart';
import '../add&edit/add&edit_food_screen.dart';
import '../add&edit/food_adding_session_viewmodel.dart';
import 'detection.dart';
import 'detection_service.dart';
import '../add&edit/discard_dialog.dart';
import 'label_mapping.dart';
import 'liveDetection_viewmodel.dart';
class FoodLiveDetectionScreen extends StatelessWidget {
  const FoodLiveDetectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => LiveDetectionViewModel(DetectionService(), c.read<FoodAddingSessionViewModel>())..init(),
      child: const _LiveDetectionView(),
    );
  }
}

class _LiveDetectionView extends StatelessWidget {
  const _LiveDetectionView();

  @override
  Widget build(BuildContext context) {
    final liveDetectionVM = context.read<LiveDetectionViewModel>();

    final ready = context.select((LiveDetectionViewModel v) => v.isCameraViewReady);
    final error = context.select((LiveDetectionViewModel v) => v.error);
    final toast = context.select((LiveDetectionViewModel v) => v.toast);

    final canConfirmDetection = context.select((LiveDetectionViewModel v) => v.canConfirmDetection);
    final confirmedCount = context.select((LiveDetectionViewModel v) => v.confirmedDetectionCount);

    return PopScope(
      canPop: confirmedCount == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await discardUnsavedDialog(context) && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (ready && liveDetectionVM.camController != null)
              _cameraLayer(liveDetectionVM.camController!)
            else if (error != null)
              _errorLayer(error, liveDetectionVM)
            else
              const Center(child: CircularProgressIndicator()),
            SafeArea(
              child: Column(
                children: [

                  SizedBox(height: 25),

                  _instructionBanner(),

                  if (toast != null) _toastPill(toast),

                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _confirmDetectionButton(liveDetectionVM, canConfirmDetection),

                        const SizedBox(height: 10),

                        _finishFoodDetectingButton(context, liveDetectionVM, confirmedCount),

                        const SizedBox(height: 5),

                        _manualFoodAddButton(context, liveDetectionVM)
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

  // Przycisk do zatwierdzania detekcji pojedyńczego produktu.
  Widget _confirmDetectionButton(LiveDetectionViewModel vm, bool canConfirm) {
    return _AnimatedPillButton(
      label: 'Zatwierdź produkt',
      onPressed: canConfirm ? vm.confirmDetection : null,
      icon: Icons.check,
    );
  }

  // Przycisk do zakończenia detekcji produktów i przejścia do ekranu z ich zapisywaniem.
  Widget _finishFoodDetectingButton(BuildContext context, LiveDetectionViewModel vm, int count) {
    final enabled = count > 0;
    return _AnimatedPillButton(
      label: 'Zakończ skanowanie produktów',
      onPressed: enabled ? () => vm.goToFoodAddingScreen(context) : null,
      icon: Icons.done,
    );
  }

  // Przejscie do manualnego dodawania produktów
  Widget _manualFoodAddButton(BuildContext context, LiveDetectionViewModel liveDetectionVM) {
    return TextButton(
      onPressed: () => liveDetectionVM.goToFoodAddingScreen(context),
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      child: const Text('Dodaj produkty ręcznie'),
    );
  }

  // Banner tłumaczący użytkownikowi co ma zrobić na tym ekranie.
  Widget _instructionBanner() => Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
    child: const Text(
      'Postaw produkt przed obiektywem aby go wykryć',
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );

  // Toast z informacją
  Widget _toastPill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
    ),
  );

  // Warstwa dla błędów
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
  Widget _cameraLayer(CameraController c) {
    final size = c.value.previewSize!;
    return SizedBox.expand(
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: size.height,
            height: size.width,
            child: Stack(
              children: [
                Positioned.fill(child: CameraPreview(c)),
                Positioned.fill(
                  child: Selector<LiveDetectionViewModel, Detection?>(
                    selector: (_, vm) => vm.stableDetection,
                    builder: (_, det, __) => CustomPaint(painter: DetectionPainter(det)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Klasa do wyświetlania wyników detekcji na obrazie kamery
class DetectionPainter extends CustomPainter {
  DetectionPainter(this.detection);

  final Detection? detection;

  @override
  void paint(Canvas canvas, Size size) {
    if (detection == null) return;
    final d = detection!;

    final color = switch (d.confidence) {
      >= 0.85 => Colors.green,
      >= 0.7 => Colors.orange,
      _ => Colors.red,
    };

    final strokeWidth = size.width * 0.008;
    final halfStroke = strokeWidth / 2;
    const radius = Radius.circular(20);

    final boxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;

    final b = d.boundingBox;
    final rect = Rect.fromLTRB(
      b.left * size.width,
      b.top * size.height,
      b.right * size.width,
      b.bottom * size.height,
    );

    // Padding i tekst ograniczony do szerokości boxa
    const padH = 12.0;
    const padV = 6.0;
    final maxTextWidth = (rect.width - padH * 2).clamp(0.0, size.width);

    final label = TextPainter(
      text: TextSpan(
        text: mapLabelToName(d.label),
        style: TextStyle(
          color: Colors.white,
          fontSize: size.width * 0.04,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '...',
    )..layout(maxWidth: maxTextWidth);

    final labelHeight = label.height + padV * 2;
    final fitsAbove = rect.top - labelHeight >= 0;

    // Główny box
    final boxRRect = RRect.fromRectAndCorners(
      rect,
      topLeft: fitsAbove ? Radius.zero : radius,
      topRight: fitsAbove ? Radius.zero : radius,
      bottomLeft: radius,
      bottomRight: radius,
    );
    canvas.drawRRect(boxRRect, boxPaint);

    // Etykieta
    final labelTop = fitsAbove ? rect.top - labelHeight : rect.top - halfStroke;
    final labelRect = Rect.fromLTWH(
      rect.left - halfStroke,
      labelTop,
      rect.width + strokeWidth,
      labelHeight + halfStroke,
    );

    final labelBgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        labelRect,
        topLeft: radius,
        topRight: radius,
        bottomLeft: Radius.zero,
        bottomRight: Radius.zero,
      ),
      labelBgPaint,
    );

    label.paint(canvas, Offset(rect.left + padH, labelTop + padV));
  }

  @override
  bool shouldRepaint(DetectionPainter old) => old.detection != detection;
}

// Przycisk w kształcie pigułki, który zmienia swój wygląd w zależności od tego czy jest aktywny.
class _AnimatedPillButton extends StatelessWidget {
  const _AnimatedPillButton({required this.label, required this.onPressed, this.icon, this.verticalPadding = 16, this.horizontalPadding = 16});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double verticalPadding;
  final double horizontalPadding;

  static const double _radius = 30;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius));
    final padding = EdgeInsets.symmetric(vertical: verticalPadding, horizontal: horizontalPadding);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      reverseDuration: const Duration(milliseconds: 100),
      child: enabled
          ? foodSaverGradientContainer(
              key: const ValueKey('pill_enabled'),
              borderRadius: _radius,
              child: FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: padding,
                  shape: shape,
                ),
                child: _content(),
              ),
            )
          : OutlinedButton(
              key: const ValueKey('pill_disabled'),
              onPressed: null,
              style: OutlinedButton.styleFrom(
                disabledBackgroundColor: Colors.black.withOpacity(0.35),
                disabledForegroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white54, width: 1.5),
                padding: padding,
                shape: shape,
              ),
              child: _content(),
            ),
    );
  }

  Widget _content() => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
      Flexible(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
