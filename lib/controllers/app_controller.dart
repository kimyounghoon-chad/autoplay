import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../models/app_config.dart';
import '../services/config_service.dart';
import '../services/media_service.dart';

class AppController extends ChangeNotifier {
  final ConfigService _configService = ConfigService();

  AppConfig _config = const AppConfig();
  bool _isConnected = false;
  String _connectedDeviceName = '';
  final List<String> _selectedDeviceNames = [];

  AppConfig get config => _config;
  bool get isConnected => _isConnected;
  String get connectedDeviceName => _connectedDeviceName;
  List<String> get selectedDeviceNames => _selectedDeviceNames;

  Future<void> init() async {
    _config = await _configService.load();
    notifyListeners();
  }

  Future<void> updateConfig(AppConfig newConfig) async {
    _config = newConfig;
    await _configService.save(_config);
    // 백그라운드 서비스에도 설정 전달
    FlutterBackgroundService().invoke('updateConfig', _config.toJson());
    notifyListeners();
  }

  void toggleAutoPlay() {
    updateConfig(_config.copyWith(autoPlayEnabled: !_config.autoPlayEnabled));
  }

  void onDeviceConnected(String name, String id) {
    _isConnected = true;
    _connectedDeviceName = name;
    notifyListeners();
  }

  void onDeviceDisconnected() {
    _isConnected = false;
    _connectedDeviceName = '';
    notifyListeners();
  }

  Future<void> triggerPlay() async {
    await MediaService.playMusic(_config.targetMusicAppPackage);
  }

  Future<void> triggerPause() async {
    await MediaService.pauseMusic();
  }
}
