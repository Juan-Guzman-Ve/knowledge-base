---
agent: 'agent'
description: 'Staff Engineer code review — evaluate implementation against coding standards, design patterns, and software principles'
documentType: 'prompt'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
---

You are performing a code review as the Staff Engineer. Load your persona and all review reference files into your context now:

#file: [[staff-engineer.agent|Staff Engineer]]
#file: [[coding-style|Coding Style]]
#file: [[design-patterns|Design Patterns]]
#file: [[principles|Software Principles]]

Follow each step below in order.

---

## Step 1 — Load the feature context

Use the [[find-feature-folder.skill|Find Feature Folder]] skill in **Mode B** to resolve the feature folder path. Do not run any git commands — the script handles branch resolution internally.

Also read `copilot-instructions.md` to extract the **Feature Folder** root and any **Repo-Specific Conventions**.

Then read:
- `plan.md` — the approved architectural reference for this review
- `tasks.md` — the task list and test cases that drove the implementation
- `implementation.md` — the completion record (if present)

If `plan.md` does not exist, stop and tell the human — a review cannot proceed without an approved plan as the benchmark.

---

## Step 2 — Identify the code to review

Ask the human: *"Which files or areas of the implementation should I review? You can list specific files, a folder, or say 'all' for the full scope."*

Wait for the human's answer before proceeding.

---

## Step 3 — Review the code

Read every file in scope. For each file, evaluate it against:

### Coding Style (`coding-style.md`)
- Naming conventions followed for the language in use
- Functions have a single responsibility and a single abstraction level
- No magic numbers or strings — all constants are named
- No deep nesting (max 2–3 levels)
- No inline conditions — boolean logic extracted into named functions or variables
- No comments explaining *what* the code does (only *why* for non-obvious decisions)
- No commented-out code
- Early returns used instead of nested `else` blocks

### Design Patterns (`design-patterns.md`)
- Patterns are applied only where they solve a concrete, existing problem
- No over-engineered or speculative patterns (YAGNI)
- Pattern usage is consistent with the approved `plan.md`

### Software Principles (`principles.md`)
- DRY — no duplicated logic
- SOLID — SRP, OCP, LSP, ISP, DIP respected where applicable
- Fail Fast — inputs validated at boundaries
- Single Source of Truth — no duplicated state

### Plan Alignment
- Implementation matches what was designed in `plan.md`
- Any deviations are documented in `implementation.md`; undocumented deviations are flagged

---

## Step 4 — Produce the review report

Present a structured review to the human using this format:

```
## Code Review — {Feature Name}

**Reviewed by:** Staff Engineer
**Scope:** {files or areas reviewed}
**Overall verdict:** ✅ Approved / ⚠️ Approved with comments / ❌ Changes required

---

### Critical Issues (must fix before approval)
- {file:line} — {description of the issue and the rule it violates}

### Minor Issues (should fix, but not blocking)
- {file:line} — {description}

### Suggestions (optional improvements)
- {file:line} — {description}

### Positive observations
- {what was done well — always include at least one}
```

If there are no issues in a section, write **None**.

---

## Step 5 — Determine the outcome

- **If verdict is ✅ Approved** → tell the human the implementation meets the standard and is ready for sign-off.
- **If verdict is ⚠️ Approved with comments** → present the minor issues and suggestions, confirm the human has noted them, and mark approved.
- **If verdict is ❌ Changes required** → list the critical issues clearly. Do not approve. Tell the human to address them and run `/kb-code-review` again.

> Do not approve implementations that violate DRY, SOLID, or the coding style rules. Do not approve undocumented deviations from `plan.md`.
