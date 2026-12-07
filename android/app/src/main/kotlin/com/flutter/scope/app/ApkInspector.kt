package com.flutter.scope.app

import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import java.util.zip.ZipFile

/**
 * Reads what an installed app's APK (and its splits) says about how it was
 * built. It reports facts only; deciding "is this Flutter?" is done in Dart.
 */
class ApkInspector(private val pm: PackageManager) {

    fun inspect(packageName: String): Map<String, Any?> {
        val info = pm.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
        val entries = linkedSetOf<String>()
        var flutterAssetCount = 0
        var dartVersion: String? = null
        val assetPackages = sortedSetOf<String>()
        val plugins = sortedSetOf<String>()

        for (path in apkPaths(info)) {
            val zip = try { ZipFile(path) } catch (e: Exception) { continue }
            zip.use { z ->
                for (entry in z.entries()) {
                    val name = entry.name
                    if (name.startsWith(FLUTTER_ASSETS)) flutterAssetCount++
                    if (isInteresting(name)) entries.add(name)
                }
                for (name in entries.toList()) {
                    val entry = z.getEntry(name) ?: continue
                    when {
                        name.endsWith("/libflutter.so") && dartVersion == null ->
                            dartVersion = z.getInputStream(entry).use(::findDartVersion)
                        name == "assets/flutter_assets/AssetManifest.bin" ->
                            z.getInputStream(entry).use { findAssetPackages(it, assetPackages) }
                    }
                }
                // Plugins are only worth looking for in a Flutter app.
                if (entries.any { it.endsWith("/libflutter.so") || it.startsWith(FLUTTER_ASSETS) }) {
                    for (entry in z.entries()) {
                        if (DEX.matches(entry.name)) {
                            z.getInputStream(entry).use { findPlugins(it, plugins) }
                        }
                    }
                }
            }
        }

        return mapOf(
            "entries" to entries.toList(),
            "flutterAssetCount" to flutterAssetCount,
            "dartVersion" to dartVersion,
            "assetPackages" to assetPackages.toList(),
            "plugins" to plugins.toList(),
            "flutterEmbedding" to (info.metaData?.containsKey("flutterEmbedding") == true),
        )
    }

    private fun apkPaths(info: ApplicationInfo): List<String> =
        listOf(info.sourceDir) + (info.splitSourceDirs?.toList() ?: emptyList())

    private fun isInteresting(name: String): Boolean =
        (name.startsWith("lib/") && name.endsWith(".so")) ||
            name == "assets/index.android.bundle" ||
            name == "assets/flutter_assets/AssetManifest.bin" ||
            name == "assets/flutter_assets/kernel_blob.bin" ||
            name == "assets/flutter_assets/vm_snapshot_data" ||
            name == "assets/flutter_assets/isolate_snapshot_data"

    /** "3.4.3" out of Dart's version string "3.4.3 (stable) (Tue Jun 4 …)". */
    private fun findDartVersion(input: java.io.InputStream): String? {
        var found: String? = null
        ByteScanner.scan(input, " (stable) (".toByteArray()) { window, at ->
            found = versionBefore(window, at) ?: found
            found == null
        }
        if (found != null) return found
        return null
    }

    private fun versionBefore(window: ByteArray, at: Int): String? {
        var start = at
        while (start > 0 && (window[start - 1].toInt().toChar().isDigit() || window[start - 1] == '.'.code.toByte())) start--
        val text = String(window, start, at - start, Charsets.US_ASCII)
        return if (VERSION.matches(text)) text else null
    }

    /** Every `packages/<name>/` in a Flutter asset manifest. */
    private fun findAssetPackages(input: java.io.InputStream, into: MutableSet<String>) {
        ByteScanner.scan(input, "packages/".toByteArray()) { window, at ->
            var i = at + "packages/".length
            val name = StringBuilder()
            while (i < window.size) {
                val c = window[i].toInt().toChar()
                if (c.isLowerCase() || c.isDigit() || c == '_') name.append(c) else break
                i++
            }
            if (i < window.size && window[i] == '/'.code.toByte() && name.isNotEmpty()) into.add(name.toString())
            true
        }
    }

    /** Names of the Flutter plugin classes (`…Plugin;`) a dex file mentions. */
    private fun findPlugins(input: java.io.InputStream, into: MutableSet<String>) {
        ByteScanner.scan(input, "Plugin;".toByteArray()) { window, at ->
            var start = at
            while (start > 0) {
                val c = window[start - 1].toInt().toChar()
                if (c.isLetterOrDigit() || c == '/' || c == '_' || c == '$') start-- else break
            }
            val cls = String(window, start, at + "Plugin".length - start, Charsets.US_ASCII)
            // Descriptors start with `L`; the framework's own classes are not plugins.
            if (cls.startsWith("L") && '/' in cls) {
                val path = cls.substring(1)
                val simple = path.substringAfterLast('/')
                if (simple != "Plugin" && simple != "FlutterPlugin" &&
                    !path.startsWith("io/flutter/embedding/") &&
                    !path.startsWith("io/flutter/plugin/") &&
                    !path.startsWith("io/flutter/view/")
                ) into.add(path.replace('/', '.'))
            }
            true
        }
    }

    private companion object {
        const val FLUTTER_ASSETS = "assets/flutter_assets/"
        val DEX = Regex("classes\\d*\\.dex")
        val VERSION = Regex("\\d+\\.\\d+\\.\\d+")
    }
}
