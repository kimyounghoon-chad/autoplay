import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import '../models/app_config.dart';
import '../services/media_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<BluetoothDevice> _pairedDevices = [];
  List<MusicApp> _musicApps = [];
  bool _loadingDevices = true;
  bool _loadingApps = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // 페어링된 블루투스 기기 로드
    final devices = await FlutterBluePlus.bondedDevices;
    if (mounted) setState(() { _pairedDevices = devices; _loadingDevices = false; });

    // 설치된 음악 앱 로드
    final apps = await MediaService.getInstalledMusicApps();
    if (mounted) setState(() { _musicApps = apps; _loadingApps = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        foregroundColor: Colors.white,
        title: const Text(
          '설정',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('완료',
                style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Consumer<AppController>(
        builder: (context, controller, _) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: [
              // ── 섹션 1: 자동재생 설정 ──────────────────────────────
              _sectionHeader('⚙️ 기본 설정'),
              _card(children: [
                _switchTile(
                  title: '자동재생 활성화',
                  subtitle: '블루투스 연결 시 자동으로 음악 재생',
                  value: controller.config.autoPlayEnabled,
                  onChanged: (v) => controller.updateConfig(
                    controller.config.copyWith(autoPlayEnabled: v),
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),
                _switchTile(
                  title: '연결 해제 시 자동 일시정지',
                  subtitle: '블루투스가 끊기면 음악을 자동으로 멈춤',
                  value: controller.config.autoPauseOnDisconnect,
                  onChanged: (v) => controller.updateConfig(
                    controller.config.copyWith(autoPauseOnDisconnect: v),
                  ),
                ),
              ]),

              const SizedBox(height: 24),

              // ── 섹션 2: 블루투스 기기 선택 ─────────────────────────
              _sectionHeader('🎧 트리거 블루투스 기기'),
              _sectionSubtitle('선택한 기기 연결 시에만 자동재생됩니다.\n선택 안 하면 모든 기기에 반응합니다.'),
              const SizedBox(height: 10),
              _loadingDevices
                  ? _loadingCard()
                  : _pairedDevices.isEmpty
                      ? _emptyCard('페어링된 블루투스 기기가 없습니다.\n설정 → 블루투스에서 기기를 먼저 연결해 주세요.')
                      : _card(
                          children: _pairedDevices.asMap().entries.map((entry) {
                            final i = entry.key;
                            final device = entry.value;
                            final deviceId = device.remoteId.str;
                            final deviceName = device.platformName.isEmpty
                                ? '알 수 없는 기기'
                                : device.platformName;
                            final selected = controller.config.selectedDeviceIds
                                .contains(deviceId);
                            return Column(
                              children: [
                                if (i > 0)
                                  const Divider(color: Colors.white12, height: 1),
                                _deviceTile(
                                  name: deviceName,
                                  id: deviceId,
                                  selected: selected,
                                  onTap: () {
                                    final ids = List<String>.from(
                                        controller.config.selectedDeviceIds);
                                    if (selected) {
                                      ids.remove(deviceId);
                                    } else {
                                      ids.add(deviceId);
                                    }
                                    controller.updateConfig(
                                      controller.config.copyWith(
                                        selectedDeviceIds: ids,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            );
                          }).toList(),
                        ),

              const SizedBox(height: 24),

              // ── 섹션 3: 음악 앱 선택 ────────────────────────────────
              _sectionHeader('🎵 음악 앱 선택'),
              _sectionSubtitle('연결 시 자동으로 실행하고 재생할 앱을 선택하세요.'),
              const SizedBox(height: 10),
              _loadingApps
                  ? _loadingCard()
                  : _musicApps.isEmpty
                      ? _emptyCard('설치된 음악 앱을 찾지 못했습니다.\nSpotify, YouTube Music 등을 먼저 설치해 주세요.')
                      : _card(
                          children: _musicApps.asMap().entries.map((entry) {
                            final i = entry.key;
                            final app = entry.value;
                            final selected = controller.config
                                    .targetMusicAppPackage ==
                                app.packageName;
                            return Column(
                              children: [
                                if (i > 0)
                                  const Divider(color: Colors.white12, height: 1),
                                _appTile(
                                  app: app,
                                  selected: selected,
                                  onTap: () => controller.updateConfig(
                                    controller.config.copyWith(
                                      targetMusicAppPackage: app.packageName,
                                      targetMusicAppName: app.appName,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            )),
      );

  Widget _sectionSubtitle(String text) => Text(text,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.4),
        fontSize: 12,
        height: 1.5,
      ));

  Widget _card({required List<Widget> children}) => Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(children: children),
      );

  Widget _loadingCard() => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6C63FF),
            strokeWidth: 2,
          ),
        ),
      );

  Widget _emptyCard(String message) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Center(
          child: Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 13,
                height: 1.6,
              )),
        ),
      );

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      SwitchListTile(
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: Text(subtitle,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF6C63FF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      );

  Widget _deviceTile({
    required String name,
    required String id,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected
                ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                : const Color(0xFF2A2A3E),
          ),
          child: Icon(
            Icons.headphones_rounded,
            color: selected ? const Color(0xFF6C63FF) : Colors.white38,
            size: 20,
          ),
        ),
        title: Text(name,
            style: TextStyle(
              color: selected ? const Color(0xFF6C63FF) : Colors.white,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            )),
        subtitle: Text(id,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3), fontSize: 11)),
        trailing: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? const Color(0xFF6C63FF) : Colors.transparent,
            border: Border.all(
              color: selected ? const Color(0xFF6C63FF) : Colors.white24,
              width: 2,
            ),
          ),
          child: selected
              ? const Icon(Icons.check, color: Colors.white, size: 14)
              : null,
        ),
      );

  Widget _appTile({
    required MusicApp app,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected
                ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                : const Color(0xFF2A2A3E),
          ),
          child: Icon(
            Icons.music_note_rounded,
            color: selected ? const Color(0xFF6C63FF) : Colors.white38,
            size: 20,
          ),
        ),
        title: Text(app.appName,
            style: TextStyle(
              color: selected ? const Color(0xFF6C63FF) : Colors.white,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            )),
        subtitle: Text(app.packageName,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3), fontSize: 10)),
        trailing: Radio<String>(
          value: app.packageName,
          groupValue: selected ? app.packageName : null,
          onChanged: (_) => onTap(),
          activeColor: const Color(0xFF6C63FF),
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFF6C63FF);
            }
            return Colors.white24;
          }),
        ),
      );
}
