# Architecture

Dependencies point inward: `app` -> `features` -> `engines` -> `core`.
`data` implements interfaces owned by engines. UI holds no biomechanics logic.
Modules are added only when their interfaces are defined.

## Decisions
- Android only.
- No pose provider selected until the Phase 2 benchmark.
- No third-party runtime dependencies in Phase 0.
