class AppConfig {
  /// 트리거할 블루투스 기기 MAC 주소 목록
  final List<String> selectedDeviceIds;

  /// 제어할 음악 앱 패키지명 (예: com.spotify.music)
  final String? targetMusicAppPackage;

  /// 음악 앱 표시 이름
  final String? targetMusicAppName;

  /// 자동재생 활성화 여부
  final bool autoPlayEnabled;

  /// 연결 해제 시 자동 일시정지
  final bool autoPauseOnDisconnect;

  const AppConfig({
    this.selectedDeviceIds = const [],
    this.targetMusicAppPackage,
    this.targetMusicAppName,
    this.autoPlayEnabled = true,
    this.autoPauseOnDisconnect = true,
  });

  AppConfig copyWith({
    List<String>? selectedDeviceIds,
    String? targetMusicAppPackage,
    String? targetMusicAppName,
    bool? autoPlayEnabled,
    bool? autoPauseOnDisconnect,
  }) {
    return AppConfig(
      selectedDeviceIds: selectedDeviceIds ?? this.selectedDeviceIds,
      targetMusicAppPackage:
          targetMusicAppPackage ?? this.targetMusicAppPackage,
      targetMusicAppName: targetMusicAppName ?? this.targetMusicAppName,
      autoPlayEnabled: autoPlayEnabled ?? this.autoPlayEnabled,
      autoPauseOnDisconnect:
          autoPauseOnDisconnect ?? this.autoPauseOnDisconnect,
    );
  }

  Map<String, dynamic> toJson() => {
        'selectedDeviceIds': selectedDeviceIds,
        'targetMusicAppPackage': targetMusicAppPackage,
        'targetMusicAppName': targetMusicAppName,
        'autoPlayEnabled': autoPlayEnabled,
        'autoPauseOnDisconnect': autoPauseOnDisconnect,
      };

  factory AppConfig.fromJson(Map<String, dynamic> json) => AppConfig(
        selectedDeviceIds: List<String>.from(json['selectedDeviceIds'] ?? []),
        targetMusicAppPackage: json['targetMusicAppPackage'],
        targetMusicAppName: json['targetMusicAppName'],
        autoPlayEnabled: json['autoPlayEnabled'] ?? true,
        autoPauseOnDisconnect: json['autoPauseOnDisconnect'] ?? true,
      );
}

class MusicApp {
  final String packageName;
  final String appName;

  const MusicApp({required this.packageName, required this.appName});
}
