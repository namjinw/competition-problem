import 'package:flutter/services.dart';

class Battery {
  static Future<int> getBatteryGauge() async {
    // battery => 채널이름
    final int result = await MethodChannel('battery').invokeMethod('get');

    return result;
  }
}