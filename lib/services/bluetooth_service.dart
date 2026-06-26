import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/app_config.dart';
import '../services/media_service.dart';

class BluetoothService extends ChangeNotifier {
  StreamSubscription? _connectionSubscription;
  AppConfig _config = const AppConfig();

  bool _isConnected = false;
  String _connectedDeviceName = '';
  String _connectedDeviceId = '';

  bool get isConnected => _isConnected;
  String get connectedDeviceName => _connectedDeviceName;
  String get connectedDeviceId => _connectedDeviceId;

  void updateConfig(AppConfig config) {
    _config = config;
  }

  Future<void> startListening() async {
    await Permission.bluetoothConnect.request();
    await Permission.bluetoothScan.request();

    _connectionSubscription =
        FlutterBluePlus.events.onConnectionStateChanged.listen((event) {
      final device = event.device;
      final state = event.connectionState;
      final deviceId = device.remoteId.str;

      if (state == BluetoothConnectionState.connected) {
        _isConnected = true;
        _connectedDeviceName = device.platformName.isEmpty
            ? '블루투스 기기'
            : device.platformName;
        _connectedDeviceId = deviceId;
        notifyListeners();

        // 선택된 기기인지 확인
        if (_config.autoPlayEnabled &&
            (_config.selectedDeviceIds.isEmpty ||
                _config.selectedDeviceIds.contains(deviceId))) {
          _triggerPlay();
        }
      } else if (state == BluetoothConnectionState.disconnected) {
        _isConnected = false;
        _connectedDeviceName = '';
        _connectedDeviceId = '';
        notifyListeners();

        if (_config.autoPauseOnDisconnect) {
          MediaService.pauseMusic();
        }
      }
    });
  }

  Future<void> _triggerPlay() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    await MediaService.playMusic(_config.targetMusicAppPackage);
  }

  /// 페어링된 블루투스 기기 목록 조회
  static Future<List<BluetoothDevice>> getPairedDevices() async {
    await Permission.bluetoothConnect.request();
    return FlutterBluePlus.bondedDevices;
  }

  void stopListening() {
    _connectionSubscription?.cancel();
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
