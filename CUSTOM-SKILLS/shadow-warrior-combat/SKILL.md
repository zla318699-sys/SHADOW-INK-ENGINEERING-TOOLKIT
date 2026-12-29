---
name: shadow-warrior-combat
description: "Design warrior and shadow controls, hitboxes and abilities."
---
# shadow-warrior-combat

Follow AGENTS.md and the approved phase gate. Planning only unless the user authorizes implementation separately. No downloads, external services or code execution just by invoking this skill.

## Workflow and criteria
Map controls through InputMap; keyboard/mouse first, controller optional; touch later. Define startup, active, recovery, cancel windows, dodge and guard, visible telegraphs, hitstop and damage; no combat timing tied to FPS. Shadow has independent readable timing, no arbitrary removal of player agency. Distinguish state transitions and animation events. Test whiff, hit, block, interruption, defeat, restart and target loss. Use an approved dummy scene only after Phase 1 permission.

## Deliverable
Return decisions, explicit assumptions, testable acceptance criteria, evidence available, unresolved risks and next approval needed.
