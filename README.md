# UA Framework Plugin

A three-stage AI-assisted framework that guides students through product development — from a first idea (or no idea at all) to a specification and low-fidelity wireframes a developer can build from.

The framework is delivered as a set of skills. One orchestrator routes the student to the right activity, and one sub-skill per document guides the work that produces it.

## Audience and intent

Built for students of roughly high school age working in a chat interface or coding agent (Claude Code, GitHub Copilot, Cursor/Codex) inside a VS Code / devcontainer environment. The educational goal is teaching students to think like developers oriented toward real users — not to master formal software engineering methodology. The framework is opinionated and practical: it deliberately avoids academic formalism in favor of structure that helps students recognize when they have done enough.

## Installation

Add this plugin from a marketplace that includes it (for example, this repository):

```
claude plugins add <marketplace>/ua-framework
```

The plugin has no MCP connectors and requires no external services.

## How it works

The student's project is captured in a sequence of markdown documents in the project directory. Each is prefixed `UA<n>-` so they sort in the order a reader would encounter them. The agent-maintained status file uses `UA0-` so it sorts to the top.

| File | Produced by | Purpose |
|---|---|---|
| `UA0-PROJECT-STATUS.md` | orchestrator + sub-skills | Where the project is in the process |
| `ua1-opportunity-notes.md` | `opportunity-discovery` | Friction observed, conversations, candidate opportunity |
| `ua2-positioning-statement.md` | `positioning-statement` | Geoffrey Moore paragraph + per-clause evidence record |
| `ua3-research-plan.md` | `research-plan` | Pass 2 desk research plan, sources, log |
| `ua4-interview-plan.md` | `interview-plan` | Recruiting, question areas, falsification commitments |
| `ua5-stage-2-analysis.md` | `stage-2-analysis` | Landscape, stakeholders, JTBD and scenarios |
| `ua6-specification.md` | `specification` | Screen inventory, descriptions, requirements |
| `wireframes/` (Astro) | `wireframes` | Hand-drawn wireframes built with wired-elements |

The orchestrator reads `UA0-PROJECT-STATUS.md` at the start of every session to figure out where the student is. Sub-skills update the status file at sub-stage checkpoints. The student never writes to the status file.

## The three stages

The process is sequential at the stage level. Activities inside a stage are not — students move between activities, revisit earlier work, and revise as they learn.

**Opportunity discovery (optional).** For students who do not yet have a project idea. Output: a candidate opportunity grounded in real friction observed in someone's life. Skipped for students with an existing idea or client.

**Stage 1 — Discovery.** Establishes what the problem is, who has it, and what a solution looks like. Built around Geoffrey Moore's positioning statement as the spine. Five passes (origin interview, first draft, research-driven refinement, interview planning, user interviews and revision). Loops between passes are normal.

**Stage 2 — Analysis.** Understands the world the system has to live in: existing alternatives, stakeholders, users, what people are doing today. Three sections, written in reading order but worked on non-sequentially. The positioning statement is pressure-tested again.

**Stage 3 — Specification and Wireframes.** Turns the analysis into a concrete description of the screens the system needs and low-fidelity wireframes built in Astro with wired-elements. Screen descriptions and wireframes feed each other.

The positioning statement is the through-line. Drafted in Stage 1, pressure-tested in Stage 2, made concrete in Stage 3. If a student finishes Stage 3 with a wireframe that does not deliver on the positioning statement, something has gone wrong in the chain.

## Skills

| Skill | What it covers |
|---|---|
| `ua-orchestrator` | Reads project status, routes to the right sub-skill, owns stage transitions and the status file |
| `opportunity-discovery` | Coaching students with no idea through observation, conversations, candidate opportunity |
| `positioning-statement` | Five passes of Stage 1, seven-clause Moore paragraph, per-clause evidence record |
| `research-plan` | Pass 2 desk research planning and logging |
| `interview-plan` | Pass 3 recruiting, question areas (not scripts), falsification commitments |
| `stage-2-analysis` | Landscape, stakeholders and users, jobs-to-be-done and scenarios |
| `specification` | Screen inventory, five-part screen descriptions, requirements |
| `wireframes` | Astro + wired-elements wireframe project, scenario walkthrough |

## Commands

| Command | What it does |
|---|---|
| `/ua-framework:start` | Initialize a project: detect or create `UA0-PROJECT-STATUS.md`, route to the right activity |
| `/ua-framework:status` | Show where the project is and what the next step looks like |
| `/ua-framework:advance` | Mark the current pass / section / activity complete and move to the next |

## Example session

```
You: /ua-framework:start
Claude: [reads UA0-PROJECT-STATUS.md, sees nothing]
Claude: Do you already have a project idea, a client, or are you still looking?
You: Still looking.
Claude: [invokes opportunity-discovery, starts maintaining ua1-opportunity-notes.md]
```

## Design principles baked into the skills

- **Pedagogy over compliance.** Visible checklists and formal artifacts that do not serve student thinking get cut. Cognitive habits are embedded in agent behavior.
- **Section order reflects reading order, not work order.** Documents are written so they read well when finished. The student does not work on the sections in that order.
- **The agent maintains state files; the student does not.** `UA0-PROJECT-STATUS.md` is updated by agents at every meaningful checkpoint.
- **The student updates the positioning statement; the agent does not.** The agent helps generate and execute the research plan, but the student decides what the evidence means.
- **Falsification commitments are mandatory.** Students who skip them produce confirmatory interviews; students who do them produce learning.
- **Interview guides use bullet points, not scripts.** Bullet points cannot be read aloud, which over time pushes nervous students toward the conversational version.
- **Wireframing is a specification skill, not a tooling skill.** Students learn to describe intent clearly enough for an AI to build it.
- **Git commit history is a pedagogical artifact.** Every meaningful revision gets committed. Cleaning up the history to look polished destroys the record of learning.
- **One question at a time in coaching conversations.** The agent does not stack questions. It follows what the student says rather than running down a checklist.

## Theoretical grounding

The framework draws selectively from Double Diamond (the divergent/convergent rhythm collapsed into three stages), Geoffrey Moore's positioning statement (the Stage 1 spine), Steve Blank's customer development (the earlyvangelist filter, the problem/solution interview split, hypothesis tracking), The Mom Test (asking about past behavior, not hypotheticals), IDEO Design Thinking for Educators (the conversational coaching frame), IEEE 29148 (artifact vocabulary in spirit, not formal compliance), and jobs-to-be-done (the unit of analysis for Stage 2). Students are not required to learn any of these.

## Compatibility

Skills are written to be cross-compatible across Claude Code, GitHub Copilot, and Cursor/Codex. `AGENTS.md` is the single orchestrator entry point.

## License

MIT — see LICENSE.
