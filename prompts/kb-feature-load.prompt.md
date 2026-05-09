---
agent: 'agent'
description: 'Load an existing feature — locate the folder, read all documents, and present a full status summary'
inputs:
  - id: featureIdentifier
    description: 'Feature name (e.g. user-authentication) or feature code (e.g. AB#1234 or just 1234)'
    type: promptString
documentType: 'prompt'
id: 'kb-feature-load'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [feature, load, resume, context]
---

You are loading an existing feature. Load the feature-loading instruction into your context now:

#file: [[load-feature|Load Feature Instruction]]

The human wants to work on the following feature: **${input:featureIdentifier}**

Follow each step below in order.

---

## Step 1 — Locate the feature folder

Use the [[find-feature-folder.skill|Find Feature Folder]] skill to resolve `${input:featureIdentifier}` to a concrete folder path.

The skill will:
1. Read `copilot-instructions.md` to get the **Feature Folder** root — stop and report if it is missing
2. Run `./knowledge-base/tools/find-feature-folder.ps1` with the root and the identifier
3. Return an exact path, an ambiguous list, or a no-match message

Do not attempt to locate the folder manually. Follow the skill's output exactly.

---

## Step 2 — Load all feature documents

Read every file present in the matched feature folder:

- `proposal.md`
- `spec.md`
- `plan.md`
- `tasks.md`
- `implementation.md`
- `context/latest.md` (if present)

Do not fail if any files are missing — note their absence.

---

## Step 3 — Determine the current phase

Using the presence and `Status` fields of the documents loaded in Step 2, determine the current phase as defined in `load-feature.md` Step 4.

---

## Step 4 — Present the feature summary

Present the full feature summary to the human using the format defined in `load-feature.md` Step 5.

Highlight any tasks that are currently `in progress` if `tasks.md` was loaded.

After presenting, tell the human you are ready to continue and ask what they would like to do next.

> Do not start any phase or modify any files. This command is read-only.
