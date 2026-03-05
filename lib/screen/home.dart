import 'dart:typed_data';
import 'dart:ui';

import 'package:channel/controller/battery.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  int battery = 0;
  
  Future<void> getBattery() async {
    battery = await Battery.getBatteryGauge();
    setState(() {});
    await WidgetsBinding.instance.endOfFrame; // 랜더링 끝날 때까지 기다리기

    final bytes = await capture();
    if (bytes == null) return;

    SaveImage('png', bytes);
  }

  Future<Uint8List?> capture() async {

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

  Future<void> SaveImage(String type, Uint8List bytes) async {
    final DateTime now = DateTime.now();
    final String time = DateFormat('yyyy-MM-dd, HH:mm:ss').format(now);
    final result = await MethodChannel('capture').invokeMethod('image', {
      'type' : type,
      'time' : time,
      'bytes' : bytes
    });
    print(result);
  }

  final GlobalKey key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: RepaintBoundary(
          key: key,
          child: Container(
            color: Colors.white,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.battery_4_bar, size: 80, color: Colors.green,),
                const SizedBox(height: 25,),
                Text('버튼을 눌러', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26),),
                Text('배터리 잔량을 확인해 보세요!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),),

                IconButton(onPressed: getBattery, icon: Icon(Icons.ads_click), disabledColor: Colors.black,),

                const SizedBox(height: 50,),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: CircularProgressIndicator(
                        color: Colors.greenAccent,
                        value: battery / 100,
                        backgroundColor: Colors.grey.shade300,
                      ),
                    ),

                    Text(((battery / 100) * 100).toInt().toString() + '%', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26, color: Colors.blueAccent),),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
