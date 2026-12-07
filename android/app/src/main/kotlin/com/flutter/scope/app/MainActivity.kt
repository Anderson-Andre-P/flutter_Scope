package com.flutter.scope.app

import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.util.Log
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()

    // Icons have their own queue, so drawing them never waits for a scan.
    private val iconWorker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result -> handle(call, result) }
    }

    override fun onDestroy() {
        worker.shutdownNow()
        iconWorker.shutdownNow()
        super.onDestroy()
    }

    /** Runs the call off the main thread and answers on it. */
    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        val queue = if (call.method == "icon") iconWorker else worker
        queue.execute {
            try {
                val value: Any? = when (call.method) {
                    "listApps" -> listApps(call.argument<Boolean>("includeSystem") ?: false)
                    "inspect" -> ApkInspector(packageManager).inspect(call.argument<String>("package")!!)
                    "icon" -> iconPng(call.argument<String>("package")!!, call.argument<Int>("size") ?: ICON_SIZE)
                    else -> null
                }
                main.post {
                    if (call.method in KNOWN_METHODS) result.success(value)
                    else result.notImplemented()
                }
            } catch (e: Throwable) {
                Log.w(TAG, "${call.method} failed", e)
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

    /** The launcher icon as a square PNG, or null when the app has none. */
    private fun iconPng(packageName: String, size: Int): ByteArray? = try {
        val drawable = packageManager.getApplicationIcon(packageName)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(Canvas(bitmap))
        ByteArrayOutputStream().use { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            out.toByteArray()
        }.also { bitmap.recycle() }
    } catch (e: Exception) {
        Log.w(TAG, "no icon for $packageName", e)
        null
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
        const val ICON_SIZE = 144
        const val TAG = "FlutterScope"
        val KNOWN_METHODS = setOf("listApps", "inspect", "icon")
    }
}
