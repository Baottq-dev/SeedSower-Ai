# Flutter core
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# google_mlkit_text_recognition references optional recognizers for
# Chinese / Devanagari / Japanese / Korean that we don't depend on.
# R8 would fail minifyRelease without these -dontwarn rules.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# sherpa_onnx native bindings
-keep class com.k2fsa.sherpa.onnx.** { *; }
-dontwarn com.k2fsa.sherpa.onnx.**

# llamadart / llama.cpp FFI
-keep class com.example.llamadart.** { *; }
-dontwarn com.example.llamadart.**

# Drift / sqlite3
-keep class io.flutter.plugins.sqflite.** { *; }
