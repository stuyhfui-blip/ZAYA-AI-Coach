#!/usr/bin/env sh
# Generates the Android host project; existing files are kept.
set -e
flutter create --platforms=android --org com.zaya --project-name zaya_ai_coach .
# MediaPipe model: the plugin does not ship it.
mkdir -p android/app/src/main/assets
curl -fsSL -o android/app/src/main/assets/pose_landmarker_lite.task \
  https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_lite/float16/1/pose_landmarker_lite.task
# Android 11+ hides the speech engine unless the app queries for it.
sed -i 's#<queries>#<queries><intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>#' \
  android/app/src/main/AndroidManifest.xml
grep -q TTS_SERVICE android/app/src/main/AndroidManifest.xml
flutter pub get
