package com.flutter.scope.app

import java.io.InputStream

/**
 * Looks for byte patterns in a stream without loading it whole: APK entries
 * such as libflutter.so or classes.dex are tens of MB.
 */
object ByteScanner {
    private const val CHUNK = 256 * 1024

    /** How much of the text around a match [scan] hands to the callback. */
    const val CONTEXT = 160

    /**
     * Calls [onMatch] with the bytes around every occurrence of [needle]:
     * up to [CONTEXT] before it and after it, plus the offset of the match
     * inside that window. Stops early when [onMatch] returns false.
     */
    fun scan(
        input: InputStream,
        needle: ByteArray,
        onMatch: (window: ByteArray, matchAt: Int) -> Boolean,
    ) {
        val keep = CONTEXT + needle.size
        val buffer = ByteArray(CHUNK + 2 * keep)
        var filled = 0
        // Bytes at the start of the buffer already searched in a past round.
        var searched = 0
        while (true) {
            val read = input.read(buffer, filled, buffer.size - filled)
            if (read < 0) break
            filled += read
            var from = maxOf(0, searched - needle.size + 1)
            while (true) {
                val at = indexOf(buffer, filled, needle, from)
                if (at < 0) break
                val start = maxOf(0, at - CONTEXT)
                val end = minOf(filled, at + needle.size + CONTEXT)
                if (!onMatch(buffer.copyOfRange(start, end), at - start)) return
                from = at + 1
            }
            if (filled == buffer.size) {
                // Slide: keep the tail so a match (and its context) that
                // straddles two reads is still seen whole.
                System.arraycopy(buffer, filled - keep, buffer, 0, keep)
                filled = keep
                searched = keep
            } else {
                searched = filled
            }
        }
    }

    fun indexOf(data: ByteArray, length: Int, needle: ByteArray, from: Int): Int {
        if (needle.isEmpty()) return -1
        val last = length - needle.size
        var i = from
        while (i <= last) {
            if (data[i] == needle[0]) {
                var j = 1
                while (j < needle.size && data[i + j] == needle[j]) j++
                if (j == needle.size) return i
            }
            i++
        }
        return -1
    }
}
