---
description: Start or resume a UA Framework project — detect status and route to the right activity.
---

# /ua-framework:start

Invoke the `ua-orchestrator` skill. The orchestrator will:

1. Read `UA0-PROJECT-STATUS.md` if it exists. If it doesn't, ask the student a few questions and create it.
2. Figure out where the student is in the three-stage process (or whether they need opportunity discovery first).
3. Hand off to the matching sub-skill (`opportunity-discovery`, `positioning-statement`, `research-plan`, `interview-plan`, `stage-2-analysis`, `specification`, or `wireframes`).
4. Update the status file when the student moves between stages.

If multiple skills could apply, prefer the one that owns the document the student is currently working on.
