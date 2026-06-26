import 'dart:convert';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_config.dart';

Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onBackgroundStart,
      autoStart: true,
      isForegroundMode: true,
      notificationChannelId: 'com.chadkim.autoplay.bg',
      initialNotificationTitle: 'AutoPlay',
      initialNotificationContent: '블루투스 연결 감지 중...',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(autoStart: false),
  );

  await service.startService();
}

@pragma('vm:entry-point')
void onBackgroundStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // 설정 로드
  AppConfig config = await _loadConfig();

  service.on('updateConfig').listen((data) {
    if (data != null) {
      config = AppConfig.fromJson(Map<String, dynamic>.from(data));
    }
  });

  service.on('stopService').listen((_) => service.stopSelf());

  // 블루투스 권한 요청
  await Permission.bluetoothConnect.request();

  // BT 연결 이벤트 감지
  FlutterBluePlus.events.onConnectionStateChanged.listen((event) async {
    final deviceId = event.device.remoteId.str;
    final deviceName = event.device.platformName.isEmpty
        ? '블루투스 기기'
        : event.device.platformName;

    if (event.connectionState == BluetoothConnectionState.connected) {
      // 지정된 기기인지 확인 (비어있으면 모든 기기)
      final isTargetDevice = config.selectedDeviceIds.isEmpty ||
          config.selectedDeviceIds.contains(deviceId);

      if (config.autoPlayEnabled && isTargetDevice) {
        service.invoke('deviceConnected', {
          'deviceId': deviceId,
          'deviceName': deviceName,
        });

        // 약간 딜레이 후 재생 명령 → MethodChannel은 메인 isolate에서만 사용 가능
        // 메인 앱에 이벤트 전달하여 재생 처리
        await Future.delayed(const Duration(milliseconds: 1500));
        service.invoke('triggerPlay', {
          'packageName': config.targetMusicAppPackage,
        });
      }
    } else if (event.connectionState == BluetoothConnectionState.disconnected) {
      service.invoke('deviceDisconnected', {'deviceId': deviceId});

      if (config.autoPauseOnDisconnect) {
        service.invoke('triggerPause', {});
      }
    }
  });

  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: 'AutoPlay 실행 중',
      content: '블루투스 연결 감지 중...',
    );
  }
}

Future<AppConfig> _loadConfig() async {
  final prefs = await SharedPreferences.getInstance();
  final json = prefs.getString('app_config');
  if (json == null) return const AppConfig();
  try {
    return AppConfig.fromJson(jsonDecode(json));
  } catch (_) {
    return const AppConfig();
  }
}
