import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:provider/provider.dart';
import '../controllers/app_controller.dart';
import '../screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnim;
  late Animation<double> _waveAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _waveAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _waveController, curve: Curves.easeOut));

    _listenBackgroundEvents();
  }

  void _listenBackgroundEvents() {
    final service = FlutterBackgroundService();
    final controller = Provider.of<AppController>(context, listen: false);

    service.on('deviceConnected').listen((data) {
      if (data != null && mounted) {
        controller.onDeviceConnected(data['deviceName'] ?? '', data['deviceId'] ?? '');
      }
    });

    service.on('deviceDisconnected').listen((data) {
      if (mounted) controller.onDeviceDisconnected();
    });

    service.on('triggerPlay').listen((data) async {
      if (mounted) await controller.triggerPlay();
    });

    service.on('triggerPause').listen((_) async {
      if (mounted) await controller.triggerPause();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Consumer<AppController>(
          builder: (context, controller, _) {
            return Column(
              children: [
                _buildTopBar(controller),
                Expanded(child: _buildMainContent(controller)),
                _buildBottomBar(controller),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(AppController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AutoPlay',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '자동 재생 트리거',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.4),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildToggle(controller),
        ],
      ),
    );
  }

  Widget _buildToggle(AppController controller) {
    final enabled = controller.config.autoPlayEnabled;
    return GestureDetector(
      onTap: controller.toggleAutoPlay,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)])
              : null,
          color: enabled ? null : const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              enabled ? Icons.bolt : Icons.bolt_outlined,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              enabled ? 'ON' : 'OFF',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(AppController controller) {
    final connected = controller.isConnected;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildConnectionVisual(connected),
          const SizedBox(height: 40),
          _buildStatusCard(controller),
          const SizedBox(height: 24),
          _buildConfigSummary(controller),
        ],
      ),
    );
  }

  Widget _buildConnectionVisual(bool connected) {
    return SizedBox(
      height: 220,
      width: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 파동 링 애니메이션
          if (connected)
            ...List.generate(3, (i) {
              return AnimatedBuilder(
                animation: _waveAnim,
                builder: (_, __) {
                  final delay = i * 0.33;
                  final progress = (_waveAnim.value + delay) % 1.0;
                  return Container(
                    width: 80 + progress * 140,
                    height: 80 + progress * 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF6C63FF).withValues(alpha: (1 - progress) * 0.5),
                        width: 1.5,
                      ),
                    ),
                  );
                },
              );
            }),
          // 중앙 아이콘
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, child) => Transform.scale(
              scale: connected ? _pulseAnim.value : 1.0,
              child: child,
            ),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: connected
                      ? [const Color(0xFF6C63FF), const Color(0xFF9B59B6)]
                      : [const Color(0xFF2A2A3E), const Color(0xFF1E1E2E)],
                ),
                boxShadow: connected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        )
                      ]
                    : [],
              ),
              child: Icon(
                connected ? Icons.bluetooth_connected : Icons.bluetooth_searching,
                size: 44,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(AppController controller) {
    final connected = controller.isConnected;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: connected ? const Color(0xFF0E2A1A) : const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: connected
              ? const Color(0xFF2ECC71).withValues(alpha: 0.4)
              : const Color(0xFF6C63FF).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: connected ? const Color(0xFF2ECC71) : const Color(0xFF6C63FF),
              boxShadow: [
                BoxShadow(
                  color: (connected ? const Color(0xFF2ECC71) : const Color(0xFF6C63FF))
                      .withValues(alpha: 0.6),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                connected ? '기기 연결됨' : '대기 중',
                style: TextStyle(
                  color: connected ? const Color(0xFF2ECC71) : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                connected
                    ? controller.connectedDeviceName
                    : '블루투스 기기 연결을 기다리는 중...',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfigSummary(AppController controller) {
    final config = controller.config;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          _configRow(
            icon: Icons.bluetooth,
            label: '트리거 기기',
            value: config.selectedDeviceIds.isEmpty
                ? '모든 기기 (${controller.selectedDeviceNames.isEmpty ? "설정 필요" : controller.selectedDeviceNames.join(", ")})'
                : '${config.selectedDeviceIds.length}개 기기 선택됨',
            hasWarning: config.selectedDeviceIds.isEmpty,
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 14),
          _configRow(
            icon: Icons.music_note_rounded,
            label: '음악 앱',
            value: config.targetMusicAppName ?? '선택 안 됨',
            hasWarning: config.targetMusicAppPackage == null,
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 14),
          _configRow(
            icon: Icons.pause_circle_outline,
            label: '연결 해제 시',
            value: config.autoPauseOnDisconnect ? '자동 일시정지' : '계속 재생',
            hasWarning: false,
          ),
        ],
      ),
    );
  }

  Widget _configRow({
    required IconData icon,
    required String label,
    required String value,
    required bool hasWarning,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6C63FF)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 11)),
            Text(value,
                style: TextStyle(
                  color: hasWarning ? const Color(0xFFF39C12) : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
        if (hasWarning) ...[
          const Spacer(),
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFF39C12), size: 16),
        ],
      ],
    );
  }

  Widget _buildBottomBar(AppController controller) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.settings_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                '기기 및 음악 앱 설정',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
