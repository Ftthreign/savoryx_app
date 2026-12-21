# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Drift / SQLite Native Libs
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Keep annotations & attributes for reflection-safe DTOs
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Keep offline notification listener service, dispatcher, export, and security bridges
-keep class com.ftthreign.savoryx.savoryx.notification.** { *; }
-keep class com.ftthreign.savoryx.savoryx.export.** { *; }
-keep class com.ftthreign.savoryx.savoryx.security.** { *; }
