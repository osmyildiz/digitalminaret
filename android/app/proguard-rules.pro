# MediaPipe tasks (sink mission) ship no consumer rules. Their native code
# reaches Java classes and protobuf-lite messages by name, so R8 must not
# strip or rename them.
-keep class com.google.mediapipe.** { *; }
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.mediapipe.**
-dontwarn com.google.protobuf.**

# flutter_local_notifications stores scheduled notifications as JSON via
# Gson TypeToken. With R8 optimize the generic signatures were stripped and
# every schedule/reschedule threw "Missing type parameter" (the boot
# receiver crashed, the alarm never scheduled). Rules from the plugin docs.
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
