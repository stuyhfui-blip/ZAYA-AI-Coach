#!/usr/bin/env sh
# Generates the Android host project; existing files are kept.
set -e
flutter create --platforms=android --org com.zaya --project-name zaya_ai_coach .
# MediaPipe model: the plugin does not ship it.
mkdir -p android/app/src/main/assets
curl -fsSL -o android/app/src/main/assets/pose_landmarker_lite.task \
  https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_lite/float16/1/pose_landmarker_lite.task
flutter pub get
