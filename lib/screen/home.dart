import 'dart:typed_data';
import 'dart:ui';

import 'package:channel/controller/battery.dart';
import 'package:channel/controller/img.dart';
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

    final bytes = await Img.capture(key);
    if (bytes == null) return;

    Img.SaveImage('png', bytes);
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
