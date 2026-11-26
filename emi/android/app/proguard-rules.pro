# Flutter embedding and plugin keep rules are maintained by the Flutter Gradle plugin.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }

# Deferred-component classes are unused unless Play feature delivery is enabled.
# Suppressing warnings keeps R8 from failing on optional Play Core types.
-dontwarn com.google.android.play.core.**

# WorkManager creates its Room database implementation reflectively at startup.
-keep class androidx.work.impl.WorkDatabase { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
