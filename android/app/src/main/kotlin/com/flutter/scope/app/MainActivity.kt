package com.flutter.scope.app

import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result -> handle(call, result) }
    }

    override fun onDestroy() {
        worker.shutdownNow()
        super.onDestroy()
    }

    /** Runs [work] off the main thread and answers on it. */
    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        worker.execute {
            try {
                val value: Any? = when (call.method) {
                    "listApps" -> listApps(call.argument<Boolean>("includeSystem") ?: false)
                    "inspect" -> ApkInspector(packageManager).inspect(call.argument<String>("package")!!)
                    else -> null
                }
                main.post {
                    if (call.method == "listApps" || call.method == "inspect") result.success(value)
                    else result.notImplemented()
                }
            } catch (e: Exception) {
                main.post { result.error("scan_failed", e.message, null) }
            }
        }
    }

    private fun listApps(includeSystem: Boolean): List<Map<String, Any?>> {
        val pm = packageManager
        val packages = if (Build.VERSION.SDK_INT >= 33) {
            pm.getInstalledPackages(PackageManager.PackageInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION") pm.getInstalledPackages(0)
        }
        return packages.mapNotNull { pkg ->
            val app = pkg.applicationInfo ?: return@mapNotNull null
            val system = app.flags and ApplicationInfo.FLAG_SYSTEM != 0
            if (system && !includeSystem) return@mapNotNull null
            mapOf(
                "package" to pkg.packageName,
                "label" to pm.getApplicationLabel(app).toString(),
                "versionName" to pkg.versionName,
                "versionCode" to (if (Build.VERSION.SDK_INT >= 28) pkg.longVersionCode else @Suppress("DEPRECATION") pkg.versionCode.toLong()),
                "targetSdk" to app.targetSdkVersion,
                "installer" to installerOf(pkg.packageName),
                "isSystem" to system,
            )
        }.sortedBy { (it["label"] as String).lowercase() }
    }

    private fun installerOf(packageName: String): String? = try {
        if (Build.VERSION.SDK_INT >= 30) {
            packageManager.getInstallSourceInfo(packageName).installingPackageName
        } else {
            @Suppress("DEPRECATION") packageManager.getInstallerPackageName(packageName)
        }
    } catch (e: Exception) {
        null
    }

    private companion object {
        const val CHANNEL = "com.flutter.scope.app/scanner"
    }
}
