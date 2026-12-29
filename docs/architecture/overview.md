# Architecture

Dependencies point inward: `app` -> `features` -> `engines` -> `core`.
`data` implements interfaces owned by engines. UI holds no biomechanics logic.
Modules are added only when their interfaces are defined.

## Decisions
- Android only.
- No pose provider selected until the Phase 2 benchmark.
- UI uses the official material_ui package (SDK Material is deprecated).

- Dropped-frame metrics move from Phase 1 to Phase 2: there is no frame processing to drop yet.
- Phase 3 (tracking) started before the pose provider was chosen: it depends only on PoseEstimator. The choice waits for device benchmark numbers.
- Phase 4: angles are 2D. The Movement Lab view lives inside Pose Lab for now to share the camera pipeline. Trajectories and relative segment motion are not implemented yet.
