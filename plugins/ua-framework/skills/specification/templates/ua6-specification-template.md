# UA6 — Specification

The Stage 3 deliverable. Pulls everything from Stages 1 and 2 into a single document that a developer — human or AI — can build from.

The screens are the spine. In a small project the screens are the functional requirements: each screen names what the system does in terms a user would recognize.

MVP scoping is not a section in this document. Which screens get built first emerges during wireframing as the deadline forces choices, not from a planning artifact written before the work begins.

---

## Overview

### Positioning statement

> [The current Moore paragraph, copied from `ua2-positioning-statement.md`.]

### Summary

[One short paragraph: what is being built and for whom. Plain language.]

---

## Screen inventory

A flat list of every screen the system needs.

| # | Screen | Purpose (one sentence) | Scenarios that pass through it |
|---|--------|------------------------|--------------------------------|
| 1 | [name] | [purpose] | [scenarios from ua5] |
| 2 | [name] | [purpose] | [scenarios] |

Includes screens not surfaced by any scenario, named explicitly so they don't surprise the student during wireframing:

- Login / authentication
- Account creation (if applicable)
- Settings (if applicable)
- Empty state for any screen that has data but might start with none
- Error state for any screen that does I/O that can fail
- Confirmation / success states for actions that change something irreversible

When the same screen appears in multiple scenarios, it's one entry. Those screens are load-bearing and deserve extra care.

---

## Screen descriptions

One subsection per screen. All five parts required.

### [Screen 1 — name]

- **Purpose:** [one sentence]
- **Who lands here:** [user type and how they got here — clicked X, redirected from Y, opened the bookmarked URL]
- **What's shown:** [data and content that appears — not layout, content. What information does the user need to do what they came to do?]
- **What they can do:** [each action, named]
  - [action 1]
  - [action 2]
- **Where each action goes:**
  - [action 1] → [next screen | confirmation | state change | error]
  - [action 2] → [destination]

### [Screen 2 — name]

- **Purpose:**
- **Who lands here:**
- **What's shown:**
- **What they can do:**
- **Where each action goes:**

---

## Requirements

Things that matter for what gets built but don't live anywhere else in this document. Accessibility, performance, security, data handling. If a requirement is already implicit in a screen description, it does not need to be repeated here. Short — usually a handful of bullets.

- [requirement]
- [requirement]

---

## Constraints and assumptions

What's fixed, what's being assumed, what's out of scope.

- [constraint or assumption]
- [constraint or assumption]

---

## Open questions

Things deferred or unresolved that a developer building from this would need to know about.

- [question]
- [question]
