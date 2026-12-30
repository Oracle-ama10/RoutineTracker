# flutter_local_notifications keep rules
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }

# Timezone / ThreeTen / Desugaring keep rules
-keep class com.jakewharton.threetenabp.** { *; }
-keep class org.threeten.bp.** { *; }

# Flutter keep rules
-keep class io.flutter.** { *; }

-dontwarn com.google.android.play.core.**