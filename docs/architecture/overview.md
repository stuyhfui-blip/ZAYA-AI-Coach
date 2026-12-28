# Architecture

Dependencies point inward: `app` -> `features` -> `engines` -> `core`.
`data` implements interfaces owned by engines. UI holds no biomechanics logic.
Modules are added only when their interfaces are defined.

## Decisions
- Android only.
- No pose provider selected until the Phase 2 benchmark.
- UI uses the official material_ui package (SDK Material is deprecated).

- Dropped-frame metrics move from Phase 1 to Phase 2: there is no frame processing to drop yet.
