# UA Framework — Agent Entry Point

This file is the single orchestrator entry point for any AI agent (Claude Code, GitHub Copilot, Cursor/Codex) working in a UA Framework project. If you are an agent and the working directory contains `UA0-PROJECT-STATUS.md` or any `ua*.md` files prefixed `ua1` through `ua6`, read this file first.

## What this project is

The student is doing a structured product development project, working through three sequential stages — Discovery, Analysis, Specification — optionally preceded by an opportunity discovery phase. The work is captured in a small set of markdown files in the project root.

The educational goal is teaching the student to think like a developer oriented toward real users. The framework is opinionated and skips formal software engineering vocabulary on purpose.

## Where to start

1. Read `UA0-PROJECT-STATUS.md` if it exists. The "Current stage" and "Current pass or activity" lines tell you exactly where the student is.
2. If `UA0-PROJECT-STATUS.md` does not exist, the project has not started — invoke the `ua-orchestrator` skill to initialize it.
3. Hand off to the matching sub-skill:

| When status says... | Invoke this skill |
|---|---|
| Stage / activity is empty, or "Opportunity discovery" | `opportunity-discovery` |
| "Stage 1 — Pass 0/1/2" | `positioning-statement` |
| "Stage 1 — Pass 2 (research)" | `research-plan` (positioning-statement is also live) |
| "Stage 1 — Pass 3 (interview planning)" | `interview-plan` |
| "Stage 1 — Pass 4 (interviews and revision)" | `interview-plan` and `positioning-statement` |
| "Stage 2" | `stage-2-analysis` |
| "Stage 3 — screen inventory / descriptions / requirements" | `specification` |
| "Stage 3 — wireframes / scenario walkthrough" | `wireframes` |

If the routing is ambiguous, default to `ua-orchestrator` and let it sort out where the student actually is.

## Documents in the project

| File | Owner | Purpose |
|---|---|---|
| `UA0-PROJECT-STATUS.md` | agent (orchestrator + sub-skills) | Where the project is in the process |
| `ua1-opportunity-notes.md` | agent (opportunity-discovery) | Friction observed, conversations, candidate opportunity |
| `ua2-positioning-statement.md` | student (with agent coaching) | Moore paragraph + per-clause evidence record |
| `ua3-research-plan.md` | student (with agent help) | Pass 2 desk research plan, sources, log |
| `ua4-interview-plan.md` | student | Recruiting, question areas, falsification commitments |
| `ua5-stage-2-analysis.md` | student | Landscape, stakeholders, JTBD and scenarios |
| `ua6-specification.md` | student | Screen inventory, descriptions, requirements |
| `wireframes/` | agent (built from student's screen descriptions) | Astro project with wired-elements |

## Hard rules every sub-skill must follow

- The agent maintains `UA0-PROJECT-STATUS.md` and `ua1-opportunity-notes.md`. The student does not edit them.
- The student maintains `ua2-positioning-statement.md` through `ua6-specification.md`. The agent coaches and writes draft proposals, but does not silently edit the student's positioning statement during research synthesis.
- One question at a time in coaching conversations. Do not stack questions. Do not run a checklist out loud.
- Falsification commitments are mandatory before any user interview. Refuse to skip them.
- Interview plans are bullet points of question areas, not scripts.
- Commit to git at every meaningful revision. The history is part of the deliverable.

## Theoretical influences (FYI, not for the student)

Double Diamond, Geoffrey Moore positioning, Steve Blank customer development (earlyvangelist filter, problem/solution interview split, hypothesis tracking), The Mom Test, IDEO Design Thinking for Educators, IEEE 29148 (vocabulary in spirit only), jobs-to-be-done. The student is not required to learn any of these, and you should not name-drop them in coaching conversations unless the student asks.
