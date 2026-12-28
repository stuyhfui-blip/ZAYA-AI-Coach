#!/usr/bin/env sh
# Generates the Android host project; existing files are kept.
set -e
flutter create --platforms=android --org com.zaya --project-name zaya_ai_coach .
flutter pub get
