package com.ftthreign.savoryx.savoryx

import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import com.ftthreign.savoryx.savoryx.backup.BackupIntentChannelHandler
import com.ftthreign.savoryx.savoryx.export.ReportExportChannelHandler
import com.ftthreign.savoryx.savoryx.notification.BankNotificationDispatcher
import com.ftthreign.savoryx.savoryx.notification.BankNotificationService
import com.ftthreign.savoryx.savoryx.security.SecurityChannelHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val METHOD_CHANNEL = "com.savoryx/notification_service"
        private const val EVENT_CHANNEL = "com.savoryx/notification_events"
        private const val EXPORT_CHANNEL = "com.savoryx/export"
        private const val SECURITY_CHANNEL = "com.savoryx/security"
        private const val BACKUP_INTENT_CHANNEL = "com.savoryx/backup_intent"
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var eventChannel: EventChannel? = null
    private var exportChannel: MethodChannel? = null
    private var securityChannel: MethodChannel? = null
    private var securityChannelHandler: SecurityChannelHandler? = null
    private var backupIntentChannel: MethodChannel? = null
    private var backupIntentChannelHandler: BackupIntentChannelHandler? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Enforce FLAG_SECURE by default from first frame to block screenshots and Recents leaks.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        val backupHandler = BackupIntentChannelHandler(this)
        backupIntentChannelHandler = backupHandler
        backupHandler.handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        backupIntentChannelHandler?.handleIncomingIntent(intent)
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (backupIntentChannelHandler?.handleActivityResult(requestCode, resultCode, data) == true) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isNotificationPermissionGranted" -> {
                        result.success(BankNotificationService.isPermissionGranted(this))
                    }
                    "openNotificationSettings" -> {
                        val intent = BankNotificationService.buildNotificationSettingsIntent()
                        intent.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        eventChannel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).apply {
            setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        if (events == null) {
                            return
                        }
                        BankNotificationDispatcher.setListener { notification ->
                            mainHandler.post {
                                events.success(notification.toMap())
                            }
                        }
                    }

                    override fun onCancel(arguments: Any?) {
                        BankNotificationDispatcher.clearListener()
                    }
                },
            )
        }

        exportChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXPORT_CHANNEL).apply {
            setMethodCallHandler(ReportExportChannelHandler(this@MainActivity))
        }

        val handler = SecurityChannelHandler(this@MainActivity)
        securityChannelHandler = handler
        securityChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURITY_CHANNEL).apply {
            setMethodCallHandler(handler)
        }

        val backupHandler = backupIntentChannelHandler ?: BackupIntentChannelHandler(this@MainActivity).also {
            backupIntentChannelHandler = it
        }
        val bChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_INTENT_CHANNEL).apply {
            setMethodCallHandler(backupHandler)
        }
        backupHandler.attachChannel(bChannel)
        backupIntentChannel = bChannel
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        BankNotificationDispatcher.clearListener()
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        exportChannel?.setMethodCallHandler(null)
        exportChannel = null
        securityChannelHandler?.cancelActiveAuthentication()
        securityChannelHandler = null
        securityChannel?.setMethodCallHandler(null)
        securityChannel = null
        backupIntentChannelHandler?.detachChannel()
        backupIntentChannel?.setMethodCallHandler(null)
        backupIntentChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
