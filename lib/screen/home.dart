import 'dart:ui';

import 'package:channel/controller/battery.dart';
import 'package:channel/controller/img.dart';
import 'package:channel/controller/userCon.dart';
import 'package:channel/screen/register.dart';
import 'package:channel/util/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'component/PhoneStateDialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = UserController.user;
  bool press = false;
  int battery = 0;
  final GlobalKey key = GlobalKey();

  Future<void> getBattery() async {
    press = true;
    battery = await Battery.getBatteryGauge();
    setState(() {});
  }

  Future<void> screenCapture() async {
    if (!press) {
      ShowSnackerBar(context, Icons.touch_app_outlined, '핸드폰 상태를 체크해 주세요!');
      return;
    }
    await WidgetsBinding.instance.endOfFrame; // 랜더링 끝날 때까지 기다리기

    final bytes = await Img.capture(key); // 위젯 바이트 가져오기
    if (bytes == null) return; // null이라면 반환

    Img.SaveImage('png', bytes); // 실행하기
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar(),
      body: SizedBox.expand(
        child: Stack(children: [capture(), captureButton()]),
      ),
    );
  }

  Widget captureButton() => Positioned(
    top: 15,
    left: 15,
    child: GestureDetector(
      onTap: screenCapture,
      child: Container(
        padding: const .symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.blueAccent,
          boxShadow: [
            BoxShadow(
              color: Colors.lightBlue,
              offset: const Offset(0, 3),
              blurRadius: 4,
            ),
          ],
        ),
        child: Text(
          '사진 저장',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );

  Widget capture() => RepaintBoundary(
    key: key,
    child: Container(
      width: MediaQuery.sizeOf(context).width,
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          captureTitle(),
          const SizedBox(height: 15),

          chackStateButton(),

          const SizedBox(height: 50),
          batteryGauge(),
        ],
      ),
    ),
  );

  Widget chackStateButton() => GestureDetector(
    onTap: () async {
      await getBattery();
      showModalBottomSheet(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (context) {
          return PhoneStateDialog();
        },
      );
    },
    child: Container(
      width: 100,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: .circular(50),
        color: Colors.blueAccent,
      ),
      child: Center(
        child: Icon(Icons.ads_click, size: 25, color: Colors.white),
      ),
    ),
  );

  Widget captureTitle() => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: const [
      Icon(Icons.battery_4_bar, size: 80, color: Colors.green),
      SizedBox(height: 25),
      Text(
        '버튼을 눌러',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 26),
      ),
      Text(
        '핸드폰 상태를 확인해 보세요!',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 24),
      ),
    ],
  );

  Widget batteryGauge() => Stack(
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

      Text(
        ((battery / 100) * 100).toInt().toString() + '%',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 26,
          color: Colors.blueAccent,
        ),
      ),
    ],
  );

  AppBar appBar() => AppBar(
    backgroundColor: Colors.white,
    title: const Text(
      'My Phone Data',
      style: TextStyle(height: 2, fontWeight: FontWeight.w700),
    ),
    actions: [
      Padding(
        padding: const .only(right: 16.0),
        child: user.name.isEmpty ? button() : userName(),
      ),
    ],
  );

  Widget userName() => SizedBox(
    width: 150,
    child: Align(
      alignment: .centerRight,
      child: Text.rich(
        maxLines: 1,
        overflow: TextOverflow.fade,
        TextSpan(
          children: [
            TextSpan(
              text: '${user.name}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.green,
              ),
            ),
            TextSpan(
              text: '님 환영합니다!',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );

  Widget button() => GestureDetector(
    onTap: () => Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => RegisterPage()),
      (route) => true,
    ),
    child: Container(
      padding: const .symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: .circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(100),
            offset: const Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: const Text(
        '사용자 정보 등록',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w400),
      ),
    ),
  );
}
