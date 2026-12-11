# Flutter's own keep rules are added automatically by the Flutter Gradle plugin.
# The app uses no reflection-based libraries, so only these R8 warnings need
# silencing (Flutter references Play Core for deferred components, unused here).
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
