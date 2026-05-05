---
description: Mark the current pass / section / activity complete and move to the next.
---

# /ua-framework:advance

Use this when the student believes they are done with the current step and ready to move on.

Steps the orchestrator should take:

1. Re-read `UA0-PROJECT-STATUS.md` to confirm what's currently active.
2. Re-read the document the active sub-skill owns. Check the exit criteria for the current pass / section / activity (each sub-skill SKILL.md lists them).
3. If exit criteria are not met, do not advance. List specifically what's missing and stop.
4. If exit criteria are met, append the completed step to "Completed checkpoints", advance "Current pass or activity" (or "Current stage" at a stage boundary), update "Last updated", and commit `UA0-PROJECT-STATUS.md` to git with a message like `chore(status): advance to <next step>`.
5. Hand off to the sub-skill that owns the next step.

Never advance silently. Always tell the student what just changed.
