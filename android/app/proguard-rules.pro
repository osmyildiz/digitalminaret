# MediaPipe tasks (sink mission) ship no consumer rules. Their native code
# reaches Java classes and protobuf-lite messages by name, so R8 must not
# strip or rename them.
-keep class com.google.mediapipe.** { *; }
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.mediapipe.**
-dontwarn com.google.protobuf.**
