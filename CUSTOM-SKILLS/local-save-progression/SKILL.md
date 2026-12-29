---
name: local-save-progression
description: "Design save slots, guardian healing and world unlock persistence."
---
# local-save-progression

Follow AGENTS.md and the approved phase gate. Planning only unless the user authorizes implementation separately. No downloads, external services or code execution just by invoking this skill.

## Workflow and criteria
Use user:// only, versioned schema and atomic write/backup; save player progression, world unlocks and guardian healing separately from transient combat. Validate before load, migrate safely, do not overwrite a bad save, track stable IDs. Test new game, returning to healed realm, corrupt save, interruption and restart. No cloud account or telemetry.

## Deliverable
Return decisions, explicit assumptions, testable acceptance criteria, evidence available, unresolved risks and next approval needed.
