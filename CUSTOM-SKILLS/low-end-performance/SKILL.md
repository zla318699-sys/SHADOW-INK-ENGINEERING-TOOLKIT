---
name: low-end-performance
description: "Profile the game for weak Windows laptops and later Android."
---
# low-end-performance

Follow AGENTS.md and the approved phase gate. Planning only unless the user authorizes implementation separately. No downloads, external services or code execution just by invoking this skill.

## Workflow and criteria
Historical RAM ~7 GB, verify CPU, GPU, VRAM, OS, free disk and renderer first. Compare Compatibility and Mobile using same original test scene; avoid Forward+ unless measured. Test actual hardware with CPU/GPU frame time, FPS, RAM/VRAM, loading, shader warmup and 20-minute session. Target initial 30 FPS (33.3ms) as hypothesis, not promise. Limit draw calls, lights, particles, transparent overdraw and texture sizes; use LOD/occlusion only if measured benefit. Record scene, settings, device and build.

## Deliverable
Return decisions, explicit assumptions, testable acceptance criteria, evidence available, unresolved risks and next approval needed.
