import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'detection.dart';

/// Uruchamia model detekcji (TFLite / LiteRT) na klatkach z kamery w dedykowanym izolacie.
///
/// ZAŁOŻENIA:
///  - model YOLOv8/YOLO11 wyeksportowany do TFLite, wejście float32 [1, H, W, 3] w zakresie 0..1,
///  - wyjście [1, 4 + liczba_klas, N] albo [1, N, 4 + liczba_klas] (boxy cx, cy, w, h),
///    BEZ wbudowanego NMS (NMS robimy tutaj),
///  - klatka jest skalowana z zachowaniem proporcji (letterbox z szarym tłem 114/255, tak jak podczas treningu YOLO),
///  - cały cykl życia Interpretera (utworzenie, invoke, close) odbywa się w jednym wątku izolatu,
///    bez współdzielenia surowych wskaźników C++ pomiędzy izolatami.
class DetectionService {
  // Stałe
  static const String modelAsset = 'assets/model/best_float32.tflite';
  static const String labelsAsset = 'assets/model/labels.txt';
  static const double scoreThreshold = 0.40;
  static const double iouThreshold = 0.50;
  static const int maxDetections = 5;
  static const int threads = 4;

  SendPort? _workerPort;
  Future<void>? _loadingFuture;
  bool _isDisposed = false;

  bool get isModelLoaded => _workerPort != null && !_isDisposed;

  /// Załadowanie modelu w dedykowanym izolacie roboczym i sprawdzenie jego poprawności.
  Future<void> loadModel() {
    if (isModelLoaded || _isDisposed) return Future.value();
    return _loadingFuture ??= _loadModelInternal();
  }

  Future<void> _loadModelInternal() async {
    try {
      final rawModel = await rootBundle.load(modelAsset);
      final modelBytes = rawModel.buffer.asUint8List(
        rawModel.offsetInBytes,
        rawModel.lengthInBytes,
      );

      final rawLabels = await rootBundle.loadString(labelsAsset);
      final labels = rawLabels
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList(growable: false);

      if (_isDisposed) return;

      final handshake = ReceivePort();
      await Isolate.spawn(
        _workerMain,
        _InitMsg(
          handshakePort: handshake.sendPort,
          modelData: TransferableTypedData.fromList([modelBytes]),
          labels: labels,
        ),
        debugName: 'DetectionWorkerIsolate',
      );

      final response = await handshake.first;
      handshake.close();

      if (response is _InitError) {
        throw StateError(response.message);
      }

      final port = response as SendPort;
      if (_isDisposed) {
        port.send(const _CloseMsg());
        return;
      }

      _workerPort = port;
    } finally {
      _loadingFuture = null;
    }
  }

  /// Wykonuje i zwraca detekcje ze współrzędnymi znormalizowanymi do obrazu ustawionego pionowo.
  Future<List<Detection>> detect(CameraImage image, int sensorOrientation) async {
    final port = _workerPort;
    if (port == null || _isDisposed) return const [];

    final planes = image.planes;
    if (planes.isEmpty) return const [];

    final isYuv = planes.length >= 3;
    final reply = ReceivePort();

    try {
      port.send(
        _DetectMsg(
          replyPort: reply.sendPort,
          width: image.width,
          height: image.height,
          sensorOrientation: sensorOrientation,
          isYuv: isYuv,
          yPlane: TransferableTypedData.fromList([planes[0].bytes]),
          yStride: planes[0].bytesPerRow,
          uPlane: isYuv ? TransferableTypedData.fromList([planes[1].bytes]) : null,
          vPlane: isYuv ? TransferableTypedData.fromList([planes[2].bytes]) : null,
          uvRowStride: isYuv ? planes[1].bytesPerRow : 0,
          uvPixStride: isYuv ? (planes[1].bytesPerPixel ?? 1) : 0,
        ),
      );

      final result = await reply.first;
      if (_isDisposed || result is! List<_RawDetection>) return const [];

      return result
          .map(
            (r) => Detection(
              label: r.label,
              confidence: r.confidence,
              boundingBox: Rect.fromLTRB(r.left, r.top, r.right, r.bottom),
            ),
          )
          .toList(growable: false);
    } finally {
      reply.close();
    }
  }

  void dispose() {
    _isDisposed = true;
    final port = _workerPort;
    _workerPort = null;
    port?.send(const _CloseMsg());
  }
}

// =============================================================================
// Komunikaty i logika izolatu roboczego
// =============================================================================

class _InitMsg {
  const _InitMsg({
    required this.handshakePort,
    required this.modelData,
    required this.labels,
  });

  final SendPort handshakePort;
  final TransferableTypedData modelData;
  final List<String> labels;
}

class _InitError {
  const _InitError(this.message);
  final String message;
}

class _CloseMsg {
  const _CloseMsg();
}

class _DetectMsg {
  const _DetectMsg({
    required this.replyPort,
    required this.width,
    required this.height,
    required this.sensorOrientation,
    required this.isYuv,
    required this.yPlane,
    required this.yStride,
    required this.uPlane,
    required this.vPlane,
    required this.uvRowStride,
    required this.uvPixStride,
  });

  final SendPort replyPort;
  final int width;
  final int height;
  final int sensorOrientation;
  final bool isYuv;
  final TransferableTypedData yPlane;
  final int yStride;
  final TransferableTypedData? uPlane;
  final TransferableTypedData? vPlane;
  final int uvRowStride;
  final int uvPixStride;
}

class _RawDetection {
  const _RawDetection(this.label, this.confidence, this.left, this.top, this.right, this.bottom);
  final String label;
  final double confidence;
  final double left, top, right, bottom;
}

Future<void> _workerMain(_InitMsg init) async {
  final port = ReceivePort();
  _WorkerEngine? engine;

  try {
    final modelBytes = init.modelData.materialize().asUint8List();
    engine = _WorkerEngine.create(modelBytes, init.labels);
    init.handshakePort.send(port.sendPort);
  } catch (e) {
    engine?.close();
    port.close();
    init.handshakePort.send(_InitError('$e'));
    return;
  }

  await for (final msg in port) {
    if (msg is _CloseMsg) {
      engine.close();
      port.close();
      break;
    } else if (msg is _DetectMsg) {
      try {
        msg.replyPort.send(engine.runFrame(msg));
      } catch (e) {
        debugPrint('DetectionWorker error: $e');
        msg.replyPort.send(const <_RawDetection>[]);
      }
    }
  }
}

class _WorkerEngine {
  _WorkerEngine._({
    required Interpreter interpreter,
    required List<String> labels,
    required int inH,
    required int inW,
    required bool channelsFirst,
    required int numChannels,
    required int numAnchors,
  }) : _interpreter = interpreter,
       _labels = labels,
       _inH = inH,
       _inW = inW,
       _channelsFirst = channelsFirst,
       _numChannels = numChannels,
       _numAnchors = numAnchors,
       _inputBuffer = Float32List(inH * inW * 3);

  factory _WorkerEngine.create(Uint8List modelBytes, List<String> labels) {
    final interpreter = Interpreter.fromBuffer(
      modelBytes,
      options: InterpreterOptions()..threads = DetectionService.threads,
    );

    final inTensor = interpreter.getInputTensor(0);
    if (!inTensor.type.toString().toLowerCase().contains('float32')) {
      interpreter.close();
      throw StateError(
        'Model ma wejście ${inTensor.type}, a ten serwis obsługuje tylko float32. '
        'Wyeksportuj model bez kwantyzacji int8 albo dopisz obsługę uint8.',
      );
    }

    final inShape = inTensor.shape; // [1, H, W, 3]
    if (inShape.length != 4 || inShape[3] != 3) {
      interpreter.close();
      throw StateError('Nieobsługiwany kształt wejścia modelu: $inShape (oczekiwano [1, H, W, 3])');
    }
    final inH = inShape[1];
    final inW = inShape[2];

    final outShape = interpreter.getOutputTensor(0).shape; // [1, d1, d2]
    if (outShape.length != 3) {
      interpreter.close();
      throw StateError('Nieobsługiwany kształt wyjścia modelu: $outShape');
    }

    final d1 = outShape[1];
    final d2 = outShape[2];
    final channelsFirst = d1 < d2;
    final numChannels = channelsFirst ? d1 : d2;
    final numAnchors = channelsFirst ? d2 : d1;

    final nc = numChannels - 4;
    if (labels.length != nc) {
      debugPrint(
        'DetectionService: labels.txt ma ${labels.length} klas, '
        'a model $nc. Sprawdź kolejność i liczbę etykiet.',
      );
    }

    return _WorkerEngine._(
      interpreter: interpreter,
      labels: labels,
      inH: inH,
      inW: inW,
      channelsFirst: channelsFirst,
      numChannels: numChannels,
      numAnchors: numAnchors,
    );
  }

  final Interpreter _interpreter;
  final List<String> _labels;
  final int _inH;
  final int _inW;
  final bool _channelsFirst;
  final int _numChannels;
  final int _numAnchors;
  final Float32List _inputBuffer;

  List<_RawDetection> runFrame(_DetectMsg msg) {
    final lb = _fillInput(msg);

    _interpreter.getInputTensor(0).data = _inputBuffer.buffer.asUint8List();
    _interpreter.invoke();

    final outBytes = _interpreter.getOutputTensor(0).data;
    final totalFloats = _numChannels * _numAnchors;
    final outFloats = (outBytes.offsetInBytes & 3) == 0
        ? outBytes.buffer.asFloat32List(outBytes.offsetInBytes, totalFloats)
        : Uint8List.fromList(outBytes).buffer.asFloat32List(0, totalFloats);

    return _postprocess(outFloats, lb);
  }

  /// Preprocessing: YUV420 (Android) / BGRA8888 (iOS) -> RGB float z letterboxem (114/255) zachowującym proporcje.
  _Letterbox _fillInput(_DetectMsg msg) {
    final rot = ((msg.sensorOrientation % 360) + 360) % 360;
    final sw = msg.width;
    final sh = msg.height;
    final swapped = rot == 90 || rot == 270;
    final upW = swapped ? sh : sw;
    final upH = swapped ? sw : sh;

    final scale = math.min(_inW / upW, _inH / upH);
    final newW = math.max(1, (upW * scale).round());
    final newH = math.max(1, (upH * scale).round());
    final padX = (_inW - newW) ~/ 2;
    final padY = (_inH - newH) ~/ 2;

    final buf = _inputBuffer;
    // Domyślny kolor letterboxa w Ultralytics YOLO: 114 / 255
    buf.fillRange(0, buf.length, 114.0 / 255.0);

    final isYuv = msg.isYuv;
    final yBytes = msg.yPlane.materialize().asUint8List();
    final yStride = msg.yStride;
    final uBytes = isYuv ? msg.uPlane!.materialize().asUint8List() : yBytes;
    final vBytes = isYuv ? msg.vPlane!.materialize().asUint8List() : yBytes;
    final uvRowStride = msg.uvRowStride;
    final uvPixStride = msg.uvPixStride;

    // Tablice LUT dla współrzędnych w buforze sensora (brak operacji zmiennoprzecinkowych w pętli wewnętrznej)
    final uCoord = Int32List(newW);
    final vCoord = Int32List(newH);

    for (var ox = 0; ox < newW; ox++) {
      final u = (ox + 0.5) / newW;
      final f = (rot == 90 || rot == 180) ? (1.0 - u) : u;
      final limit = swapped ? sh : sw;
      var c = (f * limit).floor();
      if (c < 0) c = 0;
      if (c >= limit) c = limit - 1;
      uCoord[ox] = c;
    }

    for (var oy = 0; oy < newH; oy++) {
      final v = (oy + 0.5) / newH;
      final f = (rot == 180 || rot == 270) ? (1.0 - v) : v;
      final limit = swapped ? sw : sh;
      var c = (f * limit).floor();
      if (c < 0) c = 0;
      if (c >= limit) c = limit - 1;
      vCoord[oy] = c;
    }

    const inv255 = 1.0 / 255.0;

    for (var oy = 0; oy < newH; oy++) {
      final vc = vCoord[oy];
      var o = ((padY + oy) * _inW + padX) * 3;

      for (var ox = 0; ox < newW; ox++) {
        final uc = uCoord[ox];
        final sx = swapped ? vc : uc;
        final sy = swapped ? uc : vc;

        int r, g, b;
        if (isYuv) {
          final y = yBytes[sy * yStride + sx];
          final uvIndex = (sy >> 1) * uvRowStride + (sx >> 1) * uvPixStride;
          final uu = uBytes[uvIndex] - 128;
          final vv = vBytes[uvIndex] - 128;
          r = y + ((1436 * vv) >> 10);
          g = y - ((352 * uu + 731 * vv) >> 10);
          b = y + ((1815 * uu) >> 10);
          if (r < 0) {
            r = 0;
          } else if (r > 255) {
            r = 255;
          }
          if (g < 0) {
            g = 0;
          } else if (g > 255) {
            g = 255;
          }
          if (b < 0) {
            b = 0;
          } else if (b > 255) {
            b = 255;
          }
        } else {
          final idx = sy * yStride + sx * 4; // BGRA
          b = yBytes[idx];
          g = yBytes[idx + 1];
          r = yBytes[idx + 2];
        }

        buf[o++] = r * inv255;
        buf[o++] = g * inv255;
        buf[o++] = b * inv255;
      }
    }

    return _Letterbox(padX: padX, padY: padY, newW: newW, newH: newH);
  }

  /// Postprocessing: dekodowanie boxów (z odwróceniem letterboxa) + NMS (osobno dla każdej klasy)
  List<_RawDetection> _postprocess(Float32List out, _Letterbox lb) {
    final nc = _numChannels - 4;
    final cands = <_Candidate>[];
    double maxCoord = 0;

    for (var a = 0; a < _numAnchors; a++) {
      double val(int c) => _channelsFirst ? out[c * _numAnchors + a] : out[a * _numChannels + c];

      var bestClass = -1;
      var bestScore = 0.0;
      for (var c = 0; c < nc; c++) {
        final s = val(4 + c);
        if (s > bestScore) {
          bestScore = s;
          bestClass = c;
        }
      }
      if (bestClass < 0 || bestScore < DetectionService.scoreThreshold) continue;

      final cx = val(0), cy = val(1), w = val(2), h = val(3);
      maxCoord = math.max(maxCoord, math.max(math.max(cx, cy), math.max(w, h)));
      cands.add(_Candidate(cx, cy, w, h, bestClass, bestScore));
    }

    final pixelBoxes = maxCoord > 1.5;
    final toModelPxX = pixelBoxes ? 1.0 : _inW.toDouble();
    final toModelPxY = pixelBoxes ? 1.0 : _inH.toDouble();

    double norm(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

    final boxes = cands.map((c) {
      final x1Px = (c.cx - c.w / 2) * toModelPxX;
      final y1Px = (c.cy - c.h / 2) * toModelPxY;
      final x2Px = (c.cx + c.w / 2) * toModelPxX;
      final y2Px = (c.cy + c.h / 2) * toModelPxY;

      return _Scored(
        norm((x1Px - lb.padX) / lb.newW),
        norm((y1Px - lb.padY) / lb.newH),
        norm((x2Px - lb.padX) / lb.newW),
        norm((y2Px - lb.padY) / lb.newH),
        c.cls,
        c.score,
      );
    }).toList()..sort((a, b) => b.score.compareTo(a.score));

    final kept = <_Scored>[];
    for (final b in boxes) {
      var suppressed = false;
      for (final k in kept) {
        if (k.cls == b.cls && _iou(k, b) > DetectionService.iouThreshold) {
          suppressed = true;
          break;
        }
      }
      if (!suppressed) kept.add(b);
      if (kept.length >= DetectionService.maxDetections) break;
    }

    return kept
        .map(
          (k) => _RawDetection(
            k.cls < _labels.length ? _labels[k.cls] : 'class_${k.cls}',
            k.score,
            k.left,
            k.top,
            k.right,
            k.bottom,
          ),
        )
        .toList(growable: false);
  }

  double _iou(_Scored a, _Scored b) {
    final left = math.max(a.left, b.left);
    final top = math.max(a.top, b.top);
    final right = math.min(a.right, b.right);
    final bottom = math.min(a.bottom, b.bottom);
    final iw = right - left;
    final ih = bottom - top;
    if (iw <= 0 || ih <= 0) return 0;
    final interArea = iw * ih;
    final union = (a.right - a.left) * (a.bottom - a.top) + (b.right - b.left) * (b.bottom - b.top) - interArea;
    return union <= 0 ? 0 : interArea / union;
  }

  void close() {
    _interpreter.close();
  }
}

class _Letterbox {
  const _Letterbox({
    required this.padX,
    required this.padY,
    required this.newW,
    required this.newH,
  });

  final int padX;
  final int padY;
  final int newW;
  final int newH;
}

class _Candidate {
  const _Candidate(this.cx, this.cy, this.w, this.h, this.cls, this.score);
  final double cx, cy, w, h;
  final int cls;
  final double score;
}

class _Scored {
  const _Scored(this.left, this.top, this.right, this.bottom, this.cls, this.score);
  final double left, top, right, bottom;
  final int cls;
  final double score;
}
