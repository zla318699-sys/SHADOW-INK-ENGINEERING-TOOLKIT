---
name: si-touch-ink-gesture
description: "Design and test mobile finger-drawn ink and temporary shadow stabilization."
---
# si-touch-ink-gesture

## Scope
Follow AGENTS.md, approved plan and current user instructions. This skill is instructions only; no standalone permission to run, install, change game or claim completion.

## Workflow
Track touch IDs, capture gesture ownership, reject UI/joystick/camera overlaps. Simplify points with bounded sample count; project screen points to valid world anchors using raycasts; validate distance, slope, clearance and progression. Separate visible stroke from collision and lifetime.

## Acceptance evidence
Test multitouch, canceled stroke, invalid anchors, expiry while crossing, pause/resume and temporary collision leak.

Return decisions, assumptions, evidence, failures and next action.
