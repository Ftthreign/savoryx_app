package com.ftthreign.savoryx.savoryx.notification

import android.app.Notification
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.util.ArrayDeque

/** Immutable notification payload captured locally on device without network egress. */
data class CapturedBankNotification(
    val packageName: String,
    val title: String,
    val text: String,
    val postTime: Long,
) {
    fun toMap(): Map<String, Any> = mapOf(
        "packageName" to packageName,
        "title" to title,
        "text" to text,
        "postTime" to postTime,
    )
}

/**
 * Thread-safe bridge dispatcher holding a bounded cold-start ring buffer (max 20)
 * until the Flutter EventChannel attaches in MainActivity.
 */
object BankNotificationDispatcher {
    private const val MAX_PENDING_EVENTS = 20

    private val lock = Any()
    private val pendingEvents = ArrayDeque<CapturedBankNotification>(MAX_PENDING_EVENTS)
    private var listener: ((CapturedBankNotification) -> Unit)? = null

    fun setListener(callback: (CapturedBankNotification) -> Unit) {
        val buffered: List<CapturedBankNotification>
        synchronized(lock) {
            listener = callback
            buffered = pendingEvents.toList()
            pendingEvents.clear()
        }
        buffered.forEach(callback)
    }

    fun clearListener() {
        synchronized(lock) {
            listener = null
        }
    }

    fun dispatch(event: CapturedBankNotification) {
        val activeListener: ((CapturedBankNotification) -> Unit)?
        synchronized(lock) {
            activeListener = listener
            if (activeListener == null) {
                if (pendingEvents.size >= MAX_PENDING_EVENTS) {
                    pendingEvents.removeFirst()
                }
                pendingEvents.addLast(event)
            }
        }
        activeListener?.invoke(event)
    }
}

/**
 * Offline Android NotificationListenerService capturing payment/QRIS alerts
 * strictly from allowlisted Indonesian banking and e-wallet applications.
 */
class BankNotificationService : NotificationListenerService() {

    companion object {
        val ALLOWED_PACKAGES: Set<String> = setOf(
            "com.bca",
            "id.co.bca.blu",
            "id.bmri.livin",
            "id.co.bri.brimo",
            "src.com.bni",
            "com.gojek.app",
            "com.gopay.app",
            "ovo.id",
            "com.shopee.id",
            "id.dana",
        )

        fun isTargetPackage(packageName: String?): Boolean {
            if (packageName.isNullOrBlank()) {
                return false
            }
            return ALLOWED_PACKAGES.contains(packageName)
        }

        fun isPermissionGranted(context: Context): Boolean {
            val enabledListeners = Settings.Secure.getString(
                context.contentResolver,
                "enabled_notification_listeners",
            )
            if (enabledListeners.isNullOrBlank()) {
                return false
            }

            val componentName = ComponentName(context, BankNotificationService::class.java)
            val flattened = componentName.flattenToString()
            val shortFlattened = componentName.flattenToShortString()
            return enabledListeners.split(':').any { entry ->
                val trimmed = entry.trim()
                trimmed.equals(flattened, ignoreCase = true) ||
                    trimmed.equals(shortFlattened, ignoreCase = true) ||
                    trimmed.startsWith("${context.packageName}/", ignoreCase = true)
            }
        }

        fun buildNotificationSettingsIntent(): Intent {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            } else {
                Intent(Settings.ACTION_SETTINGS)
            }
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val statusBarNotification = sbn ?: return
        val pkg = statusBarNotification.packageName
        if (!isTargetPackage(pkg)) {
            return
        }

        val notification = statusBarNotification.notification ?: return
        if ((notification.flags and Notification.FLAG_ONGOING_EVENT) != 0) {
            return
        }
        if ((notification.flags and Notification.FLAG_GROUP_SUMMARY) != 0) {
            return
        }

        val extras = notification.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()?.trim().orEmpty()
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()?.trim()
        val bodyText = if (!bigText.isNullOrBlank()) {
            bigText
        } else {
            extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.trim().orEmpty()
        }

        if (bodyText.isBlank()) {
            return
        }

        BankNotificationDispatcher.dispatch(
            CapturedBankNotification(
                packageName = pkg,
                title = title,
                text = bodyText,
                postTime = statusBarNotification.postTime,
            ),
        )
    }
}
