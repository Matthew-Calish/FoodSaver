import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'detection.dart';

/// Uruchamia model detekcji (TFLite) na klatkach z kamery.
///
/// ZAŁOŻENIA (dostosuj, jeśli Twój model jest inny):
///  - model YOLOv8/YOLO11 wyeksportowany do TFLite, wejście float32 [1, H, W, 3] w zakresie 0..1,
///  - wyjście [1, 4 + liczba_klas, N] albo [1, N, 4 + liczba_klas] (boxy cx, cy, w, h),
///    BEZ wbudowanego NMS (NMS robimy tutaj),
///  - klatka jest skalowana (rozciągana) do rozmiaru wejścia modelu, bez letterboxa.
class DetectorService {
  // ---- KONFIGURACJA ----
  static const String modelAsset = 'assets/model/best_float32.tflite';
  static const String labelsAsset = 'assets/model/labels.txt';
  static const double scoreThreshold = 0.40;
  static const double iouThreshold = 0.50;
  static const int maxDetections = 5;
  static const int threads = 4;
  // ----------------------

  Interpreter? _interpreter;
  IsolateInterpreter? _isolate;
  List<String> _labels = const [];

  late int _inH;
  late int _inW;
  late bool _channelsFirst;
  late int _numAnchors;
  late int _numChannels;
  late List<List<List<double>>> _output;
  late Float32List _inputBuffer;

  bool get isLoaded => _interpreter != null;

  Future<void> load() async {
    if (isLoaded) return;

    final interpreter = await Interpreter.fromAsset(
      modelAsset,
      options: InterpreterOptions()..threads = threads,
    );

    final inTensor = interpreter.getInputTensor(0);
    if (!inTensor.type.toString().toLowerCase().contains('float32')) {
      interpreter.close();
      throw StateError(
          'Model ma wejście ${inTensor.type}, a ten serwis obsługuje tylko float32. '
          'Wyeksportuj model bez kwantyzacji int8 albo dopisz obsługę uint8.');
    }
    final inShape = inTensor.shape; // [1, H, W, 3]
    _inH = inShape[1];
    _inW = inShape[2];

    final outShape = interpreter.getOutputTensor(0).shape; // [1, d1, d2]
    if (outShape.length != 3) {
      interpreter.close();
      throw StateError('Nieobsługiwany kształt wyjścia modelu: $outShape');
    }
    final d1 = outShape[1];
    final d2 = outShape[2];
    _channelsFirst = d1 < d2; // [1, 4+nc, N] vs [1, N, 4+nc]
    _numChannels = _channelsFirst ? d1 : d2;
    _numAnchors = _channelsFirst ? d2 : d1;

    _output = List.generate(
      1,
      (_) => List.generate(d1, (_) => List<double>.filled(d2, 0.0)),
    );
    _inputBuffer = Float32List(_inH * _inW * 3);

    final raw = await rootBundle.loadString(labelsAsset);
    _labels = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final nc = _numChannels - 4;
    if (_labels.length != nc) {
      debugPrint('DetectorService: labels.txt ma ${_labels.length} klas, '
          'a model $nc. Sprawdź kolejność i liczbę etykiet.');
    }

    _interpreter = interpreter;
    _isolate = await IsolateInterpreter.create(address: interpreter.address);
  }

  /// [sensorOrientation] to controller.description.sensorOrientation.
  /// Zwraca detekcje ze współrzędnymi znormalizowanymi do obrazu ustawionego pionowo.
  Future<List<Detection>> detect(CameraImage image, int sensorOrientation) async {
    final isolate = _isolate;
    if (isolate == null) return const [];

    // Konwersja klatki robiona synchronicznie, zanim oddamy sterowanie.
    _fillInput(image, sensorOrientation);

    final input = _inputBuffer.reshape([1, _inH, _inW, 3]);
    await isolate.run(input, _output);
    return _postprocess();
  }

  // ---------------------------------------------------------------------------
  // Preprocessing: YUV420 (Android) / BGRA8888 (iOS) -> RGB float, z obrotem
  // i próbkowaniem prosto do rozmiaru wejścia modelu.
  // ---------------------------------------------------------------------------
  void _fillInput(CameraImage img, int sensorOrientation) {
    final rot = ((sensorOrientation % 360) + 360) % 360;
    final sw = img.width;
    final sh = img.height;
    final planes = img.planes;
    final buf = _inputBuffer;

    final isYuv = planes.length >= 3;
    final yBytes = planes[0].bytes;
    final yStride = planes[0].bytesPerRow;
    final uBytes = isYuv ? planes[1].bytes : yBytes;
    final vBytes = isYuv ? planes[2].bytes : yBytes;
    final uvRowStride = isYuv ? planes[1].bytesPerRow : 0;
    final uvPixStride = isYuv ? (planes[1].bytesPerPixel ?? 1) : 0;

    double clamp255(double x) => x < 0 ? 0 : (x > 255 ? 255 : x);

    var o = 0;
    for (var oy = 0; oy < _inH; oy++) {
      final v = (oy + 0.5) / _inH;
      for (var ox = 0; ox < _inW; ox++) {
        final u = (ox + 0.5) / _inW;

        // Współrzędne (0..1) w buforze sensora dla piksela (u, v) obrazu pionowego.
        double fx;
        double fy;
        switch (rot) {
          case 90: // obrót o 90° w prawo (typowy tył telefonu)
            fx = v;
            fy = 1 - u;
            break;
          case 180:
            fx = 1 - u;
            fy = 1 - v;
            break;
          case 270:
            fx = 1 - v;
            fy = u;
            break;
          default:
            fx = u;
            fy = v;
        }

        var sx = (fx * sw).floor();
        var sy = (fy * sh).floor();
        if (sx < 0) sx = 0;
        if (sy < 0) sy = 0;
        if (sx >= sw) sx = sw - 1;
        if (sy >= sh) sy = sh - 1;

        double r, g, b;
        if (isYuv) {
          final y = yBytes[sy * yStride + sx].toDouble();
          final uvIndex = (sy >> 1) * uvRowStride + (sx >> 1) * uvPixStride;
          final uu = uBytes[uvIndex].toDouble() - 128;
          final vv = vBytes[uvIndex].toDouble() - 128;
          r = clamp255(y + 1.402 * vv);
          g = clamp255(y - 0.344136 * uu - 0.714136 * vv);
          b = clamp255(y + 1.772 * uu);
        } else {
          final idx = sy * yStride + sx * 4; // BGRA
          b = yBytes[idx].toDouble();
          g = yBytes[idx + 1].toDouble();
          r = yBytes[idx + 2].toDouble();
        }

        buf[o++] = r / 255.0;
        buf[o++] = g / 255.0;
        buf[o++] = b / 255.0;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Postprocessing: dekodowanie boxów + NMS (osobno dla każdej klasy)
  // ---------------------------------------------------------------------------
  List<Detection> _postprocess() {
    final out = _output[0];
    final nc = _numChannels - 4;
    final cands = <_Candidate>[];
    double maxCoord = 0;

    for (var a = 0; a < _numAnchors; a++) {
      double val(int c) => _channelsFirst ? out[c][a] : out[a][c];

      var bestClass = -1;
      var bestScore = 0.0;
      for (var c = 0; c < nc; c++) {
        final s = val(4 + c);
        if (s > bestScore) {
          bestScore = s;
          bestClass = c;
        }
      }
      if (bestClass < 0 || bestScore < scoreThreshold) continue;

      final cx = val(0), cy = val(1), w = val(2), h = val(3);
      maxCoord = math.max(maxCoord, math.max(math.max(cx, cy), math.max(w, h)));
      cands.add(_Candidate(cx, cy, w, h, bestClass, bestScore));
    }

    // Część eksportów daje boxy w pikselach (0..H/W), część znormalizowane (0..1).
    final pixelBoxes = maxCoord > 1.5;
    final kx = pixelBoxes ? 1.0 / _inW : 1.0;
    final ky = pixelBoxes ? 1.0 / _inH : 1.0;

    double norm(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

    final boxes = cands.map((c) {
      return _Scored(
        Rect.fromLTRB(
          norm((c.cx - c.w / 2) * kx),
          norm((c.cy - c.h / 2) * ky),
          norm((c.cx + c.w / 2) * kx),
          norm((c.cy + c.h / 2) * ky),
        ),
        c.cls,
        c.score,
      );
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final kept = <_Scored>[];
    for (final b in boxes) {
      var suppressed = false;
      for (final k in kept) {
        if (k.cls == b.cls && _iou(k.rect, b.rect) > iouThreshold) {
          suppressed = true;
          break;
        }
      }
      if (!suppressed) kept.add(b);
      if (kept.length >= maxDetections) break;
    }

    return kept
        .map((k) => Detection(
              label: k.cls < _labels.length ? _labels[k.cls] : 'class_${k.cls}',
              confidence: k.score,
              boundingBox: k.rect,
            ))
        .toList();
  }

  double _iou(Rect a, Rect b) {
    final inter = a.intersect(b);
    if (inter.width <= 0 || inter.height <= 0) return 0;
    final interArea = inter.width * inter.height;
    final union = a.width * a.height + b.width * b.height - interArea;
    return union <= 0 ? 0 : interArea / union;
  }

  void dispose() {
    _isolate?.close();
    _interpreter?.close();
    _isolate = null;
    _interpreter = null;
  }
}

class _Candidate {
  _Candidate(this.cx, this.cy, this.w, this.h, this.cls, this.score);
  final double cx, cy, w, h;
  final int cls;
  final double score;
}

class _Scored {
  _Scored(this.rect, this.cls, this.score);
  final Rect rect;
  final int cls;
  final double score;
}
