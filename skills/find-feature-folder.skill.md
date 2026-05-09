---
documentType: 'skill'
id: 'find-feature-folder'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [feature, folder, path, resolution]
---
# Skill — Find Feature Folder

> **Purpose:** Locate the folder for a given feature inside the repository's feature folder root, using a script rather than manual file-system exploration.
> **Triggered by:** Any step that requires resolving a feature identifier to a concrete folder path.

---

## When to Use This Skill

Use this skill whenever:

- A prompt or agent needs to find a feature folder by ticket code (`AB#1234`) or by name
- The `/kb-feature-load` prompt reaches the folder-resolution step
- Any other workflow needs to confirm a feature folder exists before reading or writing files

---

## Input

Feature folders follow the naming convention: `{slug}-AB#{number}` (e.g. `watson-study-metrics-AB#2271880`).

| Parameter | Description | Example |
|---|---|---|
| `-Root` | Absolute or relative path to the features directory, read from `copilot-instructions.md` | `src/features` |
| `FeatureIdentifier` | The raw input from the user — a ticket code, numeric ID, or name fragment | `AB#2271880`, `2271880`, `watson-metrics` |

---

## Execution Flow

There are two usage modes depending on the calling context.

### Mode A — Resolve from user input (e.g. `/kb-feature-load`)

1. Read `copilot-instructions.md` at the repository root and extract the **Feature Folder** path. If the file is missing or has no Feature Folder entry, stop and tell the user the repo must be bootstrapped first with `/kb-bootstrap-repo`.

2. Run the script:

```powershell
pwsh "./knowledge-base/tools/find-feature-folder.ps1" -Root "{featureFolderRoot}" -FeatureIdentifier "{featureIdentifier}"
```

### Mode B — Resolve from active feature (e.g. all phase prompts)

Use this mode when the feature to locate is the one currently being worked on.

> **Do not run any git commands.** The script handles branch resolution internally via the `-FromCurrentBranch` flag. Pass only `-Root` and `-FromCurrentBranch` — nothing else.

1. Read `copilot-instructions.md` at the repository root and extract the **Feature Folder** path.

2. Run the script:

```powershell
pwsh "./knowledge-base/tools/find-feature-folder.ps1" -Root "{featureFolderRoot}" -FromCurrentBranch
```

---

### Interpreting output (both modes)

3. Interpret the output using the prefix on the first line:

| Output prefix | Meaning | Action |
|---|---|---|
| `MATCH: {path}` | Exactly one folder found | Extract the path and proceed |
| `AMBIGUOUS: ...` | Multiple folders match | Present the list to the user and ask which one to load |
| `NO_MATCH: ...` | No folder found | Report the message verbatim and stop |

---

## Error Handling

| Situation | Action |
|---|---|
| `-Root` does not exist | Script exits with code 2 and prints an error. Report to the user and stop. |
| Script cannot be found at `./knowledge-base/tools/` | Verify the agent is running from the repo root and the `knowledge-base` folder is present. |
| Exit code 1, prefix `NO_MATCH` | Report: *"No feature folder found matching '{identifier}'. Check the identifier and try again."* |
