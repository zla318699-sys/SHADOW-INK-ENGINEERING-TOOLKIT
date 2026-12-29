---
name: si-mobile-shader-budget
description: "Review ink wash materials, paper grain and transparent VFX on mobile."
---
# si-mobile-shader-budget

## Scope
Follow AGENTS.md, approved plan and current user instructions. This skill is instructions only; no standalone permission to run, install, change game or claim completion.

## Workflow
Use bounded noise, tileable grain, precomputed textures, stable projected brush texture; minimize screen reads, layered blending and dynamic lights. Favor Mobile/Compatibility variants; use a shared material library; no Forward+ dependency without test.

## Acceptance evidence
Compare same 3D scene at identical camera/settings; report GPU/CPU frame time, memory, overdraw and screenshots.

Return decisions, assumptions, evidence, failures and next action.
