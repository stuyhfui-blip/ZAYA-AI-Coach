# ZAYA AI Coach

Standalone Android movement analysis engine. Independent from the ZAYA app.

## Status
Camera, pose, tracking, angles, squat and push-up coaching and Arabic voice.
Thresholds are provisional; accuracy is not yet measured (see docs/testing).

## Setup
    sh tool/bootstrap.sh
    flutter analyze && flutter test
    flutter build apk --debug

Then commit the generated `android/` folder and `pubspec.lock`.

## Roadmap
0 Foundation, 1 Camera, 2 Pose benchmark, 3 Tracking, 4 Biomechanics,
5 Movement, 6 Exercises, 7 Repetitions, 8 Form, 9 Coaching,
10 Validation, 11 Integration.
