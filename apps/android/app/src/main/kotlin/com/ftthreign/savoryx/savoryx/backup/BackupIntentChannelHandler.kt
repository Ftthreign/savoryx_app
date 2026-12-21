package com.ftthreign.savoryx.savoryx.backup

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

/**
 * Native Android MethodChannel handler ("com.savoryx/backup_intent") for:
 * 1. Deep file association (ACTION_VIEW for `.svrxbk` from File Manager, WhatsApp, Telegram)
 * 2. Storage Access Framework (SAF) document picker (`pickBackupFile`)
 *
 * Copies `content://` streams into app-private `cacheDir/imports/` with a 10 MB cap
 * so Flutter can inspect and restore `.svrxbk` archives with zero heavy SDK dependencies.
 */
class BackupIntentChannelHandler(
    private val activity: Activity,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val REQUEST_CODE_PICK_BACKUP = 9139
        private const val MAX_IMPORT_BYTES = 10L * 1024L * 1024L // 10 MB
    }

    private var channel: MethodChannel? = null
    private var pendingInitialPath: String? = null
    private var pendingPickerResult: MethodChannel.Result? = null

    fun attachChannel(methodChannel: MethodChannel) {
        channel = methodChannel
    }

    fun detachChannel() {
        channel = null
        pendingPickerResult?.success(null)
        pendingPickerResult = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "consumeInitialBackupFilePath" -> {
                val path = pendingInitialPath
                pendingInitialPath = null
                result.success(path)
            }
            "pickBackupFile" -> {
                if (pendingPickerResult != null) {
                    result.error(
                        "PICKER_ALREADY_ACTIVE",
                        "A backup file picker request is already in progress.",
                        null,
                    )
                    return
                }
                pendingPickerResult = result
                val pickerIntent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                    putExtra(
                        Intent.EXTRA_MIME_TYPES,
                        arrayOf("application/x-savoryx-backup", "application/octet-stream", "*/*"),
                    )
                }
                activity.startActivityForResult(pickerIntent, REQUEST_CODE_PICK_BACKUP)
            }
            else -> result.notImplemented()
        }
    }

    fun handleIncomingIntent(intent: Intent?) {
        if (intent == null || intent.action != Intent.ACTION_VIEW) {
            return
        }
        val uri = intent.data ?: return
        val cachedPath = copyUriToImportCache(uri) ?: return

        val attachedChannel = channel
        if (attachedChannel != null) {
            activity.runOnUiThread {
                attachedChannel.invokeMethod("onBackupFileOpened", cachedPath)
            }
        } else {
            pendingInitialPath = cachedPath
        }
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE_PICK_BACKUP) {
            return false
        }
        val result = pendingPickerResult ?: return true
        pendingPickerResult = null

        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            result.success(null)
            return true
        }

        val uri = data.data ?: run {
            result.success(null)
            return true
        }
        val cachedPath = copyUriToImportCache(uri)
        if (cachedPath == null) {
            result.error("IMPORT_FAILED", "Unable to read selected .svrxbk file.", null)
        } else {
            result.success(cachedPath)
        }
        return true
    }

    private fun copyUriToImportCache(uri: Uri): String? {
        return try {
            val importDir = File(activity.cacheDir, "imports").apply { mkdirs() }
            val rawName = resolveDisplayName(uri) ?: "imported_backup.svrxbk"
            val sanitized = rawName.replace(Regex("[^A-Za-z0-9._-]"), "_")
            val finalName = if (sanitized.lowercase().endsWith(".svrxbk")) {
                sanitized
            } else {
                "$sanitized.svrxbk"
            }
            val targetFile = File(importDir, "${System.currentTimeMillis()}_$finalName")

            activity.contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(targetFile).use { output ->
                    val buffer = ByteArray(16 * 1024)
                    var total = 0L
                    while (true) {
                        val read = input.read(buffer)
                        if (read <= 0) break
                        total += read
                        if (total > MAX_IMPORT_BYTES) {
                            targetFile.delete()
                            return null
                        }
                        output.write(buffer, 0, read)
                    }
                    output.flush()
                }
            } ?: return null

            targetFile.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    private fun resolveDisplayName(uri: Uri): String? {
        if (uri.scheme == "file") {
            return uri.lastPathSegment
        }
        return activity.contentResolver.query(
            uri,
            arrayOf(OpenableColumns.DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (index >= 0) cursor.getString(index) else null
            } else {
                null
            }
        }
    }
}
