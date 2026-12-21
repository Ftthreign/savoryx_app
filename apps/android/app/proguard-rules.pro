# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Drift / SQLite & SQLCipher Native Libs
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**
-keep class net.sqlcipher.** { *; }
-dontwarn net.sqlcipher.**

# AndroidX FileProvider for offline PNG/PDF export sharing
-keep class androidx.core.content.FileProvider { *; }

# Keep annotations & attributes for reflection-safe DTOs
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Keep offline notification listener service, dispatcher, export, security, and backup intent bridges
-keep class com.ftthreign.savoryx.savoryx.notification.** { *; }
-keep class com.ftthreign.savoryx.savoryx.export.** { *; }
-keep class com.ftthreign.savoryx.savoryx.security.** { *; }
-keep class com.ftthreign.savoryx.savoryx.backup.** { *; }

# Strip verbose/debug Android log calls in R8 release builds (zero log leakage & smaller DEX)
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
