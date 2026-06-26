import 'package:flutter/services.dart';
import '../models/app_config.dart';

class MediaService {
  static const _channel = MethodChannel('com.chadkim.autoplay/media');

  /// 설치된 음악 앱 목록 조회
  static Future<List<MusicApp>> getInstalledMusicApps() async {
    try {
      final List result = await _channel.invokeMethod('getInstalledMusicApps');
      return result
          .map((e) => MusicApp(
                packageName: e['packageName'] as String,
                appName: e['appName'] as String,
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// 지정 앱 실행 + 재생 명령
  static Future<void> playMusic(String? packageName) async {
    try {
      await _channel.invokeMethod('playMusic', {'packageName': packageName});
    } catch (e) {
      // 무시
    }
  }

  /// 일시정지 명령
  static Future<void> pauseMusic() async {
    try {
      await _channel.invokeMethod('pauseMusic');
    } catch (e) {
      // 무시
    }
  }

  /// 앱만 실행 (재생 명령 없이)
  static Future<void> launchApp(String packageName) async {
    try {
      await _channel.invokeMethod('launchApp', {'packageName': packageName});
    } catch (e) {
      // 무시
    }
  }
}
