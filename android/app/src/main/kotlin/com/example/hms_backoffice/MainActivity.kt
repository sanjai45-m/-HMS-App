package com.example.hms_backoffice

import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.channel.platform").setMethodCallHandler { call, result ->
            if (call.method == "getSdkInt") {
                result.success(Build.VERSION.SDK_INT)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.channel.documents").setMethodCallHandler { call, result ->
            when (call.method) {
                "saveFileToDownloads" -> {
                    // For PDF files - keep existing logic
                    val fileName = call.argument<String>("fileName") ?: "download.pdf"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.error("NO_BYTES", "No bytes provided", null)
                        return@setMethodCallHandler
                    }
                    try {
                        // Check if it's an Excel file
                        val isExcel = fileName.endsWith(".xlsx", ignoreCase = true)
                        val mimeType = if (isExcel) {
                            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                        } else {
                            "application/pdf"
                        }
                        val uriString = saveToDownloads(fileName, bytes, mimeType)
                        if (uriString.isEmpty()) {
                            result.error("SAVE_FAILED", "Unknown error saving file", null)
                        } else {
                            result.success(uriString)
                        }
                    } catch (se: SecurityException) {
                        result.error("PERMISSION_DENIED", se.message, null)
                    } catch (e: Exception) {
                        result.error("SAVE_ERROR", e.message, null)
                    }
                }
                "saveImageToDownloads" -> {
                    // For IMAGE files
                    val fileName = call.argument<String>("fileName") ?: "image.jpg"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.error("NO_BYTES", "No bytes provided", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val uriString = saveImageToDownloads(fileName, bytes)
                        if (uriString.isEmpty()) {
                            result.error("SAVE_FAILED", "Unknown error saving image", null)
                        } else {
                            result.success(uriString)
                        }
                    } catch (se: SecurityException) {
                        result.error("PERMISSION_DENIED", se.message, null)
                    } catch (e: Exception) {
                        result.error("SAVE_ERROR", e.message, null)
                    }
                }
                "writeLog" -> {
                    val content = call.argument<String>("content") ?: ""
                    if (content.isEmpty()) {
                        result.success(null)
                        return@setMethodCallHandler
                    }

                    try {
                        // Save log file to Downloads/expense_app_debug.log
                        val fileName = "expense_app_debug.log"
                        val mimeType = "text/plain"

                        val resolver = applicationContext.contentResolver
                        val values = ContentValues().apply {
                            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                        }

                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            values.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                            if (uri != null) {
                                resolver.openOutputStream(uri)?.use { stream ->
                                    stream.write(content.toByteArray())
                                }
                                result.success(uri.toString())
                            } else {
                                result.error("LOG_SAVE_FAILED", "Could not create log URI", null)
                            }
                        } else {
                            // Legacy Android (< Q)
                            val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                            if (!downloadsDir.exists()) downloadsDir.mkdirs()
                            val file = File(downloadsDir, fileName)
                            FileOutputStream(file, true).use { // true = append
                                it.write(content.toByteArray())
                            }
                            result.success(file.absolutePath)
                        }
                    } catch (e: Exception) {
                        result.error("LOG_ERROR", e.message, e)
                    }
                }
                "saveExcelToDownloads" -> {
                    // NEW method specifically for Excel files
                    val fileName = call.argument<String>("fileName") ?: "expenses.xlsx"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.error("NO_BYTES", "No bytes provided", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val uriString = saveExcelToDownloads(fileName, bytes)
                        if (uriString.isEmpty()) {
                            result.error("SAVE_FAILED", "Unknown error saving Excel file", null)
                        } else {
                            result.success(uriString)
                        }
                    } catch (se: SecurityException) {
                        result.error("PERMISSION_DENIED", se.message, null)
                    } catch (e: Exception) {
                        result.error("SAVE_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        Log.d("MainActivity", "Method channels registered")
    }

    private fun saveToDownloads(fileName: String, bytes: ByteArray, mimeType: String): String {
        val resolver = applicationContext.contentResolver
        val values = ContentValues()
        values.put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
        values.put(MediaStore.MediaColumns.MIME_TYPE, mimeType)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            values.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values) ?: return ""
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: return ""
            return uri.toString()
        } else {
            val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            if (!downloadsDir.exists()) {
                downloadsDir.mkdirs()
            }
            val outFile = File(downloadsDir, fileName)
            FileOutputStream(outFile).use { it.write(bytes) }
            return outFile.absolutePath
        }
    }

    // Method for saving images
    private fun saveImageToDownloads(fileName: String, bytes: ByteArray): String {
        val resolver = applicationContext.contentResolver
        val values = ContentValues()
        values.put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)

        // Determine correct MIME type based on file extension
        val mimeType = when {
            fileName.endsWith(".jpg", ignoreCase = true) ||
                    fileName.endsWith(".jpeg", ignoreCase = true) -> "image/jpeg"
            fileName.endsWith(".png", ignoreCase = true) -> "image/png"
            fileName.endsWith(".webp", ignoreCase = true) -> "image/webp"
            fileName.endsWith(".gif", ignoreCase = true) -> "image/gif"
            else -> "image/jpeg" // default
        }

        values.put(MediaStore.MediaColumns.MIME_TYPE, mimeType)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // For Android 10+, save to Pictures directory
            values.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Expenses")
            val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: return ""
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: return ""
            return uri.toString()
        } else {
            // For older Android versions
            val picturesDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
            val expenseDir = File(picturesDir, "Expenses")
            if (!expenseDir.exists()) {
                expenseDir.mkdirs()
            }
            val outFile = File(expenseDir, fileName)
            FileOutputStream(outFile).use { it.write(bytes) }

            // Notify system about new image
            val mediaScanIntent = android.content.Intent(android.content.Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
            mediaScanIntent.data = android.net.Uri.fromFile(outFile)
            sendBroadcast(mediaScanIntent)

            return outFile.absolutePath
        }
    }

    // NEW method for saving Excel files
    private fun saveExcelToDownloads(fileName: String, bytes: ByteArray): String {
        val resolver = applicationContext.contentResolver
        val values = ContentValues()
        values.put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
        values.put(MediaStore.MediaColumns.MIME_TYPE, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // For Android 10+, save to Documents directory for better organization
            values.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOCUMENTS + "/Expenses")
            val uri = resolver.insert(MediaStore.Files.getContentUri("external"), values) ?: return ""
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: return ""
            return uri.toString()
        } else {
            // For older Android versions
            val documentsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOCUMENTS)
            val expenseDir = File(documentsDir, "Expenses")
            if (!expenseDir.exists()) {
                expenseDir.mkdirs()
            }
            val outFile = File(expenseDir, fileName)
            FileOutputStream(outFile).use { it.write(bytes) }

            // Notify system about new document
            val mediaScanIntent = android.content.Intent(android.content.Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
            mediaScanIntent.data = android.net.Uri.fromFile(outFile)
            sendBroadcast(mediaScanIntent)

            return outFile.absolutePath
        }
    }
}