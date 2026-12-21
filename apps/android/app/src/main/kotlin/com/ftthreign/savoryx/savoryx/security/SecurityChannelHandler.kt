package com.ftthreign.savoryx.savoryx.security

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.view.WindowManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Native Android MethodChannel handler ("com.savoryx/security") providing
 * zero-dependency BiometricPrompt authentication (API 28+) with safe fallback
 * to Flutter's Claymorphism PIN keypad on unsupported devices or cancellation.
 */
class SecurityChannelHandler(
    private val activity: Activity,
) : MethodChannel.MethodCallHandler {

    private var activeCancellationSignal: CancellationSignal? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "canAuthenticateBiometric" -> {
                result.success(canAuthenticateBiometric())
            }
            "authenticateBiometric" -> {
                val title = call.argument<String>("title") ?: "Buka Kunci Savoryx"
                val subtitle = call.argument<String>("subtitle")
                    ?: "Verifikasi identitas untuk mengakses data finansial Anda"
                val negativeButtonText = call.argument<String>("negativeButtonText")
                    ?: "Gunakan PIN"
                authenticateBiometric(
                    title = title,
                    subtitle = subtitle,
                    negativeButtonText = negativeButtonText,
                    result = result,
                )
            }
            "setFlagSecure" -> {
                val enabled = call.argument<Boolean>("enabled") ?: true
                setFlagSecure(enabled)
                result.success(true)
            }
            "isFlagSecureEnabled" -> {
                val flags = activity.window?.attributes?.flags ?: 0
                val enabled = (flags and WindowManager.LayoutParams.FLAG_SECURE) != 0
                result.success(enabled)
            }
            else -> result.notImplemented()
        }
    }

    fun setFlagSecure(enabled: Boolean) {
        activity.runOnUiThread {
            if (enabled) {
                activity.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                activity.window?.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
        }
    }

    fun cancelActiveAuthentication() {
        activeCancellationSignal?.cancel()
        activeCancellationSignal = null
    }

    private fun canAuthenticateBiometric(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val manager = activity.getSystemService(BiometricManager::class.java) ?: return false
            val status = manager.canAuthenticate(
                BiometricManager.Authenticators.BIOMETRIC_STRONG or
                    BiometricManager.Authenticators.BIOMETRIC_WEAK,
            )
            return status == BiometricManager.BIOMETRIC_SUCCESS
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val manager = activity.getSystemService(BiometricManager::class.java) ?: return false
            @Suppress("DEPRECATION")
            return manager.canAuthenticate() == BiometricManager.BIOMETRIC_SUCCESS
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val hasFingerprint = activity.packageManager.hasSystemFeature(
                PackageManager.FEATURE_FINGERPRINT,
            )
            val keyguard = activity.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
            return hasFingerprint && (keyguard?.isDeviceSecure == true)
        }

        return false
    }

    private fun authenticateBiometric(
        title: String,
        subtitle: String,
        negativeButtonText: String,
        result: MethodChannel.Result,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P || !canAuthenticateBiometric()) {
            result.success(false)
            return
        }

        cancelActiveAuthentication()
        val replied = AtomicBoolean(false)
        val cancellationSignal = CancellationSignal()
        activeCancellationSignal = cancellationSignal

        fun replyOnce(authenticated: Boolean) {
            if (replied.compareAndSet(false, true)) {
                activeCancellationSignal = null
                activity.runOnUiThread {
                    result.success(authenticated)
                }
            }
        }

        val executor = activity.mainExecutor
        val prompt = BiometricPrompt.Builder(activity)
            .setTitle(title)
            .setSubtitle(subtitle)
            .setNegativeButton(negativeButtonText, executor) { _, _ ->
                replyOnce(false)
            }
            .build()

        prompt.authenticate(
            cancellationSignal,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(
                    authResult: BiometricPrompt.AuthenticationResult?,
                ) {
                    replyOnce(true)
                }

                override fun onAuthenticationError(
                    errorCode: Int,
                    errString: CharSequence?,
                ) {
                    replyOnce(false)
                }

                override fun onAuthenticationFailed() {
                    // Keep prompt open so OS allows retry until success or user cancel.
                }
            },
        )
    }
}
