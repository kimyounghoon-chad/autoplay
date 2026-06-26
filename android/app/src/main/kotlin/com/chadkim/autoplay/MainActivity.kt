package com.chadkim.autoplay

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 미디어 컨트롤 MethodChannel 등록
        MediaController(this).registerChannel(flutterEngine)
    }
}
