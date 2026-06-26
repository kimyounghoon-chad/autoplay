package com.chadkim.autoplay

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.view.KeyEvent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MediaController(private val context: Context) {

    companion object {
        const val CHANNEL = "com.chadkim.autoplay/media"
    }

    fun registerChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledMusicApps" -> {
                    result.success(getInstalledMusicApps())
                }
                "playMusic" -> {
                    val packageName = call.argument<String>("packageName")
                    playMusic(packageName)
                    result.success(true)
                }
                "pauseMusic" -> {
                    pauseMusic()
                    result.success(true)
                }
                "launchApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) launchApp(packageName)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** 설치된 음악 앱 목록 반환 */
    private fun getInstalledMusicApps(): List<Map<String, String>> {
        val pm = context.packageManager
        val musicApps = mutableListOf<Map<String, String>>()

        // 알려진 음악 앱 패키지 목록
        val knownMusicApps = listOf(
            "com.spotify.music" to "Spotify",
            "com.google.android.apps.youtube.music" to "YouTube Music",
            "com.apple.android.music" to "Apple Music",
            "com.melon.android" to "멜론",
            "com.kakao.music" to "카카오뮤직",
            "com.genie.android" to "지니뮤직",
            "bugs.android" to "벅스",
            "com.flo.music" to "FLO",
            "com.vibe.android" to "VIBE",
            "com.soundcloud.android" to "SoundCloud",
            "com.amazon.mp3" to "Amazon Music",
            "com.tidal.android" to "Tidal",
            "com.deezer.android" to "Deezer",
            "com.nhn.android.music" to "네이버 뮤직",
            "com.sec.android.app.music" to "Samsung Music",
            "com.google.android.music" to "Google Play Music",
        )

        // 설치된 앱만 필터링
        for ((packageName, appName) in knownMusicApps) {
            try {
                pm.getPackageInfo(packageName, 0)
                val appLabel = try {
                    pm.getApplicationLabel(pm.getApplicationInfo(packageName, 0)).toString()
                } catch (e: Exception) {
                    appName
                }
                musicApps.add(mapOf(
                    "packageName" to packageName,
                    "appName" to appLabel
                ))
            } catch (e: PackageManager.NameNotFoundException) {
                // 설치 안 됨, 무시
            }
        }

        // 미디어 Intent를 처리하는 앱도 추가 탐색
        val intent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_APP_MUSIC)
        }
        val resolvedApps = pm.queryIntentActivities(intent, 0)
        for (app in resolvedApps) {
            val pkg = app.activityInfo.packageName
            if (musicApps.none { it["packageName"] == pkg }) {
                val label = app.loadLabel(pm).toString()
                musicApps.add(mapOf("packageName" to pkg, "appName" to label))
            }
        }

        return musicApps
    }

    /** 지정 음악 앱 실행 후 재생 명령 전송 */
    private fun playMusic(packageName: String?) {
        if (packageName != null) {
            launchApp(packageName)
            // 앱이 포그라운드로 올라올 시간 확보
            Thread.sleep(1200)
        }
        dispatchMediaKey(KeyEvent.KEYCODE_MEDIA_PLAY)
    }

    /** 일시정지 명령 전송 */
    private fun pauseMusic() {
        dispatchMediaKey(KeyEvent.KEYCODE_MEDIA_PAUSE)
    }

    /** Android AudioManager를 통해 미디어 키 이벤트 전송 */
    private fun dispatchMediaKey(keyCode: Int) {
        val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        audioManager.dispatchMediaKeyEvent(
            KeyEvent(KeyEvent.ACTION_DOWN, keyCode)
        )
        audioManager.dispatchMediaKeyEvent(
            KeyEvent(KeyEvent.ACTION_UP, keyCode)
        )
    }

    /** 앱 실행 */
    private fun launchApp(packageName: String) {
        try {
            val intent = context.packageManager.getLaunchIntentForPackage(packageName)
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(intent)
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
