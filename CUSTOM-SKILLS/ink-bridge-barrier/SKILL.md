---
name: ink-bridge-barrier
description: "Design slash trails, shadow stabilization, bridges and shields."
---
# ink-bridge-barrier

Follow AGENTS.md and the approved phase gate. Planning only unless the user authorizes implementation separately. No downloads, external services or code execution just by invoking this skill.

## Workflow and criteria
An attack produces an in-world curve rendered as a cheap trail. Shadow can stabilize a trace temporarily. For bridge, choose two nearby valid anchors, snap endpoints, validate reach/clearance, add temporary walkable collision; for barrier, orient the shield in front of player and validate collision mask. Separate visual lifetime from collision lifetime. Test invalid anchors, crossing at expiry, blocked placement, duplicate hits, pause/save/reload, and boss telegraphs; define safe expiry and cleanup. No arbitrary fluid or freeform level bypass.

## Deliverable
Return decisions, explicit assumptions, testable acceptance criteria, evidence available, unresolved risks and next approval needed.
