package com.ftthreign.savoryx.savoryx.export

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

/**
 * Lightweight native Android bridge for saving exported PNG/PDF reports to Downloads
 * and opening the system Share Sheet via FileProvider without third-party plugins.
 */
class ReportExportChannelHandler(private val context: Context) :
    MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val fileName = call.argument<String>("fileName")?.trim().orEmpty()
        val mimeType = call.argument<String>("mimeType")?.trim().orEmpty()
        val bytes = call.argument<ByteArray>("bytes")

        if (fileName.isEmpty() || mimeType.isEmpty() || bytes == null || bytes.isEmpty()) {
            result.error("INVALID_EXPORT_ARGS", "Missing export file payload.", null)
            return
        }

        val sanitizedName = fileName.replace(Regex("[^A-Za-z0-9._-]"), "_")
        try {
            when (call.method) {
                "saveFile" -> {
                    val location = saveToDownloads(sanitizedName, mimeType, bytes)
                    result.success(location)
                }
                "shareFile" -> {
                    val path = shareViaFileProvider(sanitizedName, mimeType, bytes)
                    result.success(path)
                }
                else -> result.notImplemented()
            }
        } catch (ex: Exception) {
            result.error("EXPORT_FAILED", ex.message ?: "Export error", null)
        }
    }

    private fun saveToDownloads(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
    ): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = context.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/Savoryx")
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Unable to create MediaStore download entry.")
            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
                stream.flush()
            } ?: throw IllegalStateException("Unable to open output stream for export.")

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return "Downloads/Savoryx/$fileName"
        }

        val baseDir = context.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: context.cacheDir
        val targetDir = File(baseDir, "Savoryx").apply { mkdirs() }
        val targetFile = File(targetDir, fileName)
        FileOutputStream(targetFile).use { stream ->
            stream.write(bytes)
            stream.flush()
        }
        return targetFile.absolutePath
    }

    private fun shareViaFileProvider(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
    ): String {
        val exportDir = File(context.cacheDir, "exports").apply { mkdirs() }
        val targetFile = File(exportDir, fileName)
        FileOutputStream(targetFile).use { stream ->
            stream.write(bytes)
            stream.flush()
        }

        val authority = "${context.packageName}.fileprovider"
        val contentUri = FileProvider.getUriForFile(context, authority, targetFile)

        val shareIntent = Intent(Intent.ACTION_SEND).apply {
            type = mimeType
            putExtra(Intent.EXTRA_STREAM, contentUri)
            putExtra(Intent.EXTRA_SUBJECT, "Savoryx Executive Health Card")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        val chooser = Intent.createChooser(shareIntent, "Bagikan Laporan Kesehatan").apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(chooser)
        return targetFile.absolutePath
    }
}
