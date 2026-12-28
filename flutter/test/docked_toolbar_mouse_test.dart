import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/models/input_model.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

class _FfiModel extends FfiModel {
  _FfiModel(FFI ffi) : super(WeakReference(ffi));
  @override
  Rect? get rect => const Rect.fromLTWH(0, 0, 1600, 900);
}

class _FFI extends Fake implements FFI {
  _FFI() {
    ffiModel = _FfiModel(this);
    canvasModel = CanvasModel(WeakReference(this));
    inputModel = InputModel(WeakReference(this));
  }
  @override
  final SessionID sessionId = const Uuid().v4obj();
  @override
  late final FfiModel ffiModel;
  @override
  late final CanvasModel canvasModel;
  @override
  late final InputModel inputModel;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => stateGlobal.fullscreen.value = false);

  // Clicks the remote pixel (400, 300) of an image drawn at half size in the
  // middle of the canvas, which starts below the tabs and [toolbar].
  void expectClickLands(_FFI ffi, double toolbar) {
    final canvas = ffi.canvasModel..updateSize();
    final x = (canvas.size.width - 800) / 2;
    final y = (canvas.size.height - 450) / 2;
    canvas.update(x, y, 0.5);
    final pos = ffi.inputModel.handlePointerDevicePos(
      kPointerEventKindMouse,
      CanvasModel.leftToEdge + x + 200,
      CanvasModel.topToEdge + toolbar + y + 150,
      false,
      kMouseEventTypeDown,
    );
    expect((pos?.x, pos?.y), (400, 300));
  }

  test('a click lands on the pixel under it with the toolbar docked', () {
    final ffi = _FFI();
    expectClickLands(ffi, 0);
    final fullHeight = ffi.canvasModel.size.height;

    ffi.canvasModel.windowedToolbarHeight = 44;
    expectClickLands(ffi, 44);
    expect(ffi.canvasModel.size.height, fullHeight - 44);

    stateGlobal.fullscreen.value = true;
    expectClickLands(ffi, 0);
  });

  test('another window is told the height of the docked toolbar', () {
    final ffi = _FFI();
    ffi.canvasModel.windowedToolbarHeight = 44;
    final json = CanvasCoords.fromCanvasModel(ffi.canvasModel).toJson();
    expect(CanvasCoords.fromJson(json).toolbarHeight, 44);
  });
}
