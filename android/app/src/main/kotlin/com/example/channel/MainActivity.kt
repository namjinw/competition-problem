package com.example.channel

import android.content.ContentValues
import android.os.BatteryManager
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import android.widget.Toast
import androidx.core.content.ContextCompat.getSystemService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.KeyData.CHANNEL
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// MainActivity
// : FlutterActivity() => fluter 클래스의 UI 기능을 상속 받아 안드로이드 화면에 보여줌
// 👌 FlutterActivity를 기반으로 하는 MainActivity 클래스를 만든다.
// Flutter 화면을 안드로이드에서 실행하는
// 앱의 시작 Activity
class MainActivity : FlutterActivity() {

    // configureFlutterEngine
    // Flutter 안드로이드 쪽에서 Flutter 엔진을 설정할 때 호출되는 함수
    // Flutter 엔진을 설정하는 단계에서 실행되는 함수

    //    Flutter ↔ Android 통신 연결
    //    MethodChannel 등록
    //    네이티브(Android) 기능 연결

    // flutterEngine: FlutterEngine: Flutter 앱을 실행하는 엔진 객체

    //    Dart 코드 실행
    //    UI 렌더링
    //    플랫폼 통신 처리
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {

        // 부모 클래스의 함수를 의미
        // 부모 클래스가 원래 하던 기본 설정을 그대로 실행
        super.configureFlutterEngine(flutterEngine)

        // MethodChannel(메세지 전달 통로, Flutter에서 보낸 채널이름)
        // flutterEngine: Flutter 앱을 실제로 실행하는 엔진 객체

        // dartExecutor: Flutter 엔진 안에 있는 Dart 코드를 실행하는 실행기
        // binaryMessenger: Flutter ↔ Android 사이에서 메시지를 실제로 전달하는 통신 통로
        // 즉 메소드 요청이 오면 요청 채널로 대답을 보냄

        // setMethodCallHandler: MethodChannel을 통해
        // Android로 메서드를 호출했을 때 그 호출을 처리하는
        // 함수(핸들러)를 등록하는 메서드

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "battery"
        ).setMethodCallHandler { call, result ->

            // call = Flutter에서 보낸 요청 데이터
            //   어떤 함수 호출했는지
            //   어떤 데이터를 보냈는지

            // call.method: 호출 메소드 이름
            // call.arguments: flutter에서 보낸 값

            Log.d("battery" ,call.method);

            if (call.method == "get") {
                // getSystemService(BATTERY_SERVICE): “시스템 기능(서비스)”을 가져오는 함수

                // BATTERY_SERVICE: “배터리 관련 시스템 서z비스”를 의미하는 상수
                // 배터리 객체 가져오기 => 타입 변환

                // 보통 Any?를 반환 그래서 as 사용

                // as BatteryManager
                //  -> BatteryManager 타입이 맞으니까 BatteryManager로 취급할게”라는 뜻
                val batteryManger = getSystemService(BATTERY_SERVICE) as BatteryManager

                // getIntProperty
                // 배터리 관련 “정수(int) 값” 속성을 읽어오는 기능

                val batteryLevel = batteryManger.getIntProperty(
                    BatteryManager.BATTERY_PROPERTY_CAPACITY

                    // “원하는 속성”을 고르는 부분
                    // BATTERY_PROPERTY_CAPACITY: 현재 배터리 잔량(퍼센트) 를 의미
                )

                result.success(batteryLevel);
            } else {
                result.notImplemented();
            }
        }

        // 메소드 통신(데이터 보낼 통로, 메소드 이름)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "capture")
            .setMethodCallHandler { call, result ->
                if (call.method == "image") {

                    // 이미지 저장 과정 중 오류가 날 수 잇기에 try-catch를 씀
                    try {

                        // =============================================== //
                        // bytes(이미지 byte정보), time(현재 시각), type(이미지 종류) 받기
                        val image = call.argument<ByteArray>("bytes")!! // <타입>('값')
                        val time = call.argument<String>("time")!!
                        val type = call.argument<String>("type")!!
                        // =============================================== //

                        // 저장될 이미지 정보 데이터 생성
                        // ContentValues(): 저장할 데이터를 한 번에 전달하기 위한 구조체 즉 데이터 베이스임
                        val value = ContentValues().apply {
                            put(MediaStore.Images.Media.DISPLAY_NAME, "BATTERY_${time}.${type}") // 파일 이름
                            put(MediaStore.Images.Media.MIME_TYPE, "image/${type}") // 파일 타입
                            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Battery_record") // 저장 폴더
                        }

                        // 파일 정보 삽입 즉 등록

                        val uri = contentResolver.insert(
                            MediaStore.Images.Media.EXTERNAL_CONTENT_URI, // 파일 uri
                            value // 데이터 값
                        )

                        // 참고로 "실제 파일은 쓰는 건 아래 메소드"
                        contentResolver.openOutputStream(uri!!).use {
                            it!!.write(image)
                        }

                        Toast.makeText(this, "이미지가 저장 되었습니다!", Toast.LENGTH_SHORT).show()
                        result.success(uri.toString())
                    } catch (e: Exception) {
                        Log.d("Image" ,e.toString())
                    }
                } else {
                    result.notImplemented();
                }
            }
    }
}
