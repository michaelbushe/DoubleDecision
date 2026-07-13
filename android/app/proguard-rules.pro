# Flutter wrapper keep rules. The Flutter Gradle plugin supplies most rules,
# but these guard against R8 stripping engine/plugin entry points when
# minification is enabled for release builds.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep annotations and native method names.
-keepattributes *Annotation*
-keepclasseswithmembernames class * {
    native <methods>;
}
