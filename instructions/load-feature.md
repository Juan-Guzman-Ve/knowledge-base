---
documentType: 'instruction'
id: 'load-feature'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [feature, resume, load, context]
---

# Load Feature Instruction

> **Purpose:** Define how an agent must locate, load, and summarize all information for an existing feature when a human wants to resume or inspect it.
> **Applies to:** Any session where the human wants to work on a feature that has already been created.

---

## Overview

When the human provides a **feature name** or a **feature code** (e.g. `AB#1234`), the agent must:

1. Locate the correct feature folder
2. Load every document found inside it
3. Present a structured summary of the feature's current state
4. Stand ready to continue work from wherever the feature was left off

---

## Input Resolution

The human may provide either:

| Input type | Example | Match strategy |
|---|---|---|
| Feature code | `AB#1234`, `1234` | Match any folder whose name contains `AB#1234` |
| Feature name | `user-authentication` | Case-insensitive substring match against folder names |

If the input is an unformatted number (e.g. `1234`), treat it as a feature code and expand it to `AB#1234`.

---

## Step 1 — Locate the Feature Folder

Use the [[find-feature-folder.skill|Find Feature Folder]] skill in **Mode A** to resolve the human's input to a concrete folder path.

The skill handles all matching strategies defined in [Input Resolution](#input-resolution), runs `find-feature-folder.ps1` with `-FeatureIdentifier`, and returns a `MATCH:`, `AMBIGUOUS:`, or `NO_MATCH:` result. Follow the skill's output exactly — do not attempt to locate the folder manually.

---

## Step 2 — Load Feature Documents

Read every file present in the matched feature folder. The expected documents are:

| File | Phase | Required |
|---|---|---|
| `proposal.md` | Phase 0 | Optional — may not exist if feature was created manually |
| `spec.md` | Phase 1 | Optional |
| `plan.md` | Phase 2 | Optional |
| `tasks.md` | Phase 3 | Optional |
| `implementation.md` | Phase 4 | Optional |
| `context/latest.md` | Any | Optional — read if present |

Read every file that exists. Do not fail if any are missing — their absence is itself useful information about the current phase.

---

## Step 3 — Determine Current Phase

Based on which documents exist and their `Status` fields, determine the feature's current phase:

| Condition | Current phase |
|---|---|
| No documents, or only `proposal.md` | Phase 0 — Proposal |
| `spec.md` exists but is `Draft` or missing | Phase 1 — Spec in progress |
| `spec.md` is `Approved`, `plan.md` missing or `Draft` | Phase 2 — Plan in progress |
| `plan.md` is `Approved`, `tasks.md` missing or `Draft` | Phase 3 — Tasks in progress |
| `tasks.md` is `Approved` or `In Progress`, `implementation.md` missing | Phase 4 — Implementation in progress |
| `implementation.md` exists with `Status: Completed` | Feature complete |

---

## Step 4 — Present the Feature Summary

Present a structured summary to the human using this format:

```
## Feature Loaded — {Feature Name}

**Folder:** {full path to feature folder}
**Ticket:** {AB# number, or "not found" if absent}
**Current Phase:** {phase name}
**Next Step:** {what should happen next, e.g. "Resume /kb-feature-spec", "Continue /kb-feature-implement", "Feature is complete"}

---

### Document Status

| Document        | Status              |
|-----------------|---------------------|
| proposal.md     | Present / Missing   |
| spec.md         | Draft / Approved / Missing |
| plan.md         | Draft / Approved / Missing |
| tasks.md        | Draft / Approved / In Progress / Completed / Missing |
| implementation.md | Present / Missing |
| context snapshot | Present / Missing  |

---

### Summary
{2–4 sentence plain-language summary of what the feature is about, based on proposal.md or spec.md}

### Open Items
{Any open questions from the latest document, or "None"}
```

After presenting the summary, tell the human you are ready to continue and ask what they would like to do next.

---

## Rules

- **Never start any phase automatically.** Load and summarize only. Wait for the human to direct the next action.
- **Always load `context/latest.md` if it exists.** It may contain state from a previous session that supersedes earlier documents.
- **Do not modify any files during this command.** This is a read-only operation.
- **If `tasks.md` is loaded and has tasks `in progress`**, highlight those specifically so the human knows work was already in flight.

---

*Last updated: 2026-04-29*


---

*Change reason: 2026-05-01 consistency and governance update*
*Impacted files: knowledge-base-wide policy alignment*