import 'dart:math';

import 'package:channel/controller/userCon.dart';
import 'package:channel/util/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController name = TextEditingController();
  final TextEditingController phoneNumber = TextEditingController();
  final TextEditingController email = TextEditingController();

  String? nameError() {
    if (name.text.isEmpty) {
      return '이름을 입력해주세요!';
    }
    if (name.text.length < 2) {
      return '이름은 2자 이상이여야 합니다!';
    }
    return null;
  }

  String? phoneNumberError() {
    if (phoneNumber.text.isEmpty) {
      return '전화번호를 입력해주세요!';
    }
    if (!phoneNumber.text.contains('010') || phoneNumber.text.length < 11) {
      return '올바른 전화번호가 아닙니다!';
    }
    return null;
  }

  String? emailError() {
    if (email.text.isEmpty) {
      return '이메일 주소를 입력해주세요!';
    }
    if (!email.text.contains('@')) {
      return '올바른 이메일 주소가 아닙니다!';
    }
    return null;
  }

  Future<void> register() async {
    final error = nameError() ?? phoneNumberError() ?? emailError();

    if (error != null) {
      ShowSnackerBar(context, Icons.error_outline, error);
      return;
    }

    await UserController.saveUser(UserController.prefs, name.text, phoneNumber.text, email.text);
    setState(() {});
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            title(),
            const SizedBox(height: 100),
            form(),
            const SizedBox(height: 120),
            submit(),
          ],
        ),
      ),
    );
  }

  Widget submit() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8.0),
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: register,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade300,
          shape: RoundedRectangleBorder(borderRadius: .circular(8)),
        ),
        child: Text(
          '정보 등록하기',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: .w700,
          ),
        ),
      ),
    ),
  );

  Widget form() => Column(
    crossAxisAlignment: .start,
    children: [
      const Text('이름', style: TextStyle(fontSize: 20, fontWeight: .w700)),
      input(name, '사용자 이름을 입력해 주세요'),

      const SizedBox(height: 30),
      const Text('전화번호', style: TextStyle(fontSize: 20, fontWeight: .w700)),
      input(phoneNumber, '전화번호를 입력해 주세요'),

      const SizedBox(height: 35),
      const Text('이메일', style: TextStyle(fontSize: 20, fontWeight: .w700)),
      input(email, '이메일을 입력해 주세요'),
    ],
  );

  Widget input(controller, text) => SizedBox(
    width: MediaQuery.sizeOf(context).width * 0.8,
    child: TextFormField(
      cursorColor: Colors.lightGreen,
      onTapOutside: (event) => FocusScope.of(context).unfocus(),
      onEditingComplete: () => FocusScope.of(context).unfocus(),
      style: TextStyle(fontWeight: FontWeight.w700),
      controller: controller,
      textAlignVertical: TextAlignVertical.top,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.only(left: 4),
        hintText: text,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey, width: 1),
        ),
        hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.lightGreen, width: 2),
        ),
      ),
    ),
  );

  Widget title() => const Column(
    crossAxisAlignment: .start,
    children: [
      Text('사용자 정보 등록', style: TextStyle(fontSize: 24, fontWeight: .w700)),
      Text(
        '정보를 등록하고 다양한 서비스를 이용해보세요!',
        style: TextStyle(fontSize: 14, fontWeight: .w700),
      ),
    ],
  );
}
