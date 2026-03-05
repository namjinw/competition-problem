import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart' hide Uint8List;
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class Img {
  static Future<Uint8List?> capture(GlobalKey key) async {

    // **RenderObject**는 화면에 레이아웃(layout)과 페인팅(paint)을 실제로 수행하는 객체
    // 간단히 말하면 **“UI를 실제로 계산하고 그리는 엔진 레벨 객체”**

    // 특정 위젯의 RenderObject를 가져와서 RenderRepaintBoundary로 캐스팅
    RenderRepaintBoundary boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;

    // 이미지 px로 변환
    // pixelRatio는 논리 픽셀(Logical Pixel) → 실제 픽셀(Physical Pixel) 변환 비율
    // pixelRatio가 높을수록 이미지가 더 선명
    final image = await boundary.toImage(pixelRatio: 3.0);

    final byteData = await image.toByteData(format: ImageByteFormat.png);
    print(byteData?.buffer.asUint8List());
    return byteData?.buffer.asUint8List(); // Uint8List로 변환
  }

  static Future<void> SaveImage(String type, Uint8List bytes) async {
    final DateTime now = DateTime.now();
    final String time = DateFormat('yyyy-MM-dd, HH:mm:ss').format(now);
    final result = await MethodChannel('capture').invokeMethod('image', {
      'type' : type,
      'time' : time,
      'bytes' : bytes
    });
    print(result);
  }
}