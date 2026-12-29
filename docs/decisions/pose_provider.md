# Pose provider: MediaPipe (provisional default)

Small informal tests on one Android phone, one person, debug build.
Squat: both providers tracked well; neither has ground-truth totals.
Push-up (3 full, 2 half): ML Kit counted 1 of 5, MediaPipe 3 of 5 with the
first thresholds; after tuning, MediaPipe matched 3 and 2.
Latency (session averages): ML Kit 59-111 ms, MediaPipe 101-108 ms.

Thresholds were tuned on these same sessions, so this is not an accuracy
result. Revisit after Phase 10 validation. ML Kit stays switchable.
Risk: the MediaPipe plugin is a young third-party package (0.0.3, CPU only).
