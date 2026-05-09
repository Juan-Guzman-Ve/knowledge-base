---
documentType: 'instruction'
id: 'document-governance'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [governance, metadata, naming, frontmatter]
---
# Document Governance

> **Purpose:** Keep the knowledge base consistent, searchable, and conflict-free as it grows.

---

## Canonical Hierarchy

When content overlaps, apply this authority order:

1. `instructions/` (canonical rules)
2. `agents/` (role interpretation)
3. `prompts/` (execution orchestration)

---

## Frontmatter Metadata

Every markdown document must include frontmatter metadata with these keys:

| Field | Rule |
|---|---|
| `documentType` | `instruction` \| `agent` \| `prompt` \| `skill` \| `index` \| `guide` \| `note` |
| `id` | Kebab-case slug derived from the filename stem. Must be unique across the KB. For `index.md` files use `{folder}-index`. For skill/prompt/agent files strip the type suffix (e.g. `get-azure-work-item.skill.md` → `get-azure-work-item`). |
| `owner` | `knowledge-base` for all KB-owned files |
| `phase` | `n/a` unless the file belongs to a specific feature phase |
| `appliesTo` | `all` unless scoped to a stack or role |
| `canonical` | `true` for authoritative files |
| `version` | Semantic version string |
| `supersedes` | `none`, or the `id` of the file this replaces |
| `tags` | YAML list of 2–5 lowercase intent-focused keywords. Drives fuzzy search. Prefer `commits` over `git-conventions`. Index files must include `index` plus the folder name. |

Use this decision table to choose the right `documentType`:

| Condition | Decision |
|---|---|
| One consumer, short content, purely operational | Consolidate into the prompt |
| Multiple consumers OR large content OR cross-referenced by other instructions | Keep in `instructions/` |
| Rules agents need independently of any prompt (code reviews, delegation briefs) | Always keep in `instructions/` |

Instructions loaded independently by agents — regardless of which prompt triggered them — must always live in `instructions/`. This applies to: `coding-style`, `design-patterns`, `git-conventions`, `agent-prompting`, `principles`.

### Complete frontmatter reference

```yaml
---
documentType: 'instruction'
id: 'coding-style'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [naming, functions, generics]
---
```

---

## Prompt/Instruction Duplication Rule

Prompts should be orchestration-first:

- Keep complete policy and hard constraints in `instructions/`
- In prompts, reference the relevant instruction and section instead of duplicating full rule text
- Duplicate only short operational reminders required for execution flow

Use this decision table when choosing whether to keep content in `instructions/` or consolidate it into a prompt:

| Condition | Decision |
|---|---|
| One consumer, short content, purely operational | Consolidate into the prompt |
| Multiple consumers OR large content OR cross-referenced by other instructions | Keep in `instructions/` |
| Rules agents need independently of any prompt (code reviews, delegation briefs) | Always keep in `instructions/` |

Instructions loaded independently by agents — regardless of which prompt triggered them — must always live in `instructions/`. This applies to: `coding-style`, `design-patterns`, `git-conventions`, `agent-prompting`, `principles`.

---

## Link Style

Use consistent, relative Obsidian links:

- Prefer `folder/file` or `file` style targets in wikilinks
- Avoid vault-specific prefixes such as `Document Hub/...`
- Keep link targets stable when renaming files

---

## Instruction Naming Strategy

Instruction files must be descriptive, topic-first, and stable.

- Format: `<topic>-<artifact>.md` when possible
- Allowed artifact suffixes: `-workflow`, `-strategy`, `-writing`, `-conventions`, `-compression`, `-prompting`
- Index files are reserved names: `index.md`
- Do not include tool/vendor names in instruction filenames
- Prefer evolution over churn: keep existing stable names unless the current name is ambiguous

Examples:

- `init-workflow.md`
- `testing-strategy.md`
- `git-conventions.md`

---

## Prompt Naming Strategy

Prompts must use a knowledge-base namespace and action-oriented naming.

- File format: `kb-<area>-<action>.prompt.md`
- Slash command format: `/kb-<area>-<action>`
- Keep command stem equal to filename stem
- Use `feature` area for feature lifecycle commands
- Use short verbs: `start`, `load`, `spec`, `plan`, `tasks`, `implement`, `save`, `bootstrap`, `research`

Examples:

- `kb-bootstrap-repo.prompt.md` -> `/kb-bootstrap-repo`
- `kb-feature-start.prompt.md` -> `/kb-feature-start`
- `kb-feature-context-save.prompt.md` -> `/kb-feature-context-save`

---

## Change-log Footer Convention

All instruction and agent rule files should end with:

```markdown
---

*Change reason: {short reason}*
*Impacted files: {comma-separated paths or "none"}*
*Last updated: {YYYY-MM-DD}*
```

---

## Validation

Run these checks after updates:

```powershell
pwsh ./knowledge-base/tools/validate-knowledge-base.ps1
pwsh ./knowledge-base/tools/sync-skills.ps1
```

One-command aliases:

```powershell
pwsh ./knowledge-base/tools/task-alias.ps1 validate-all
pwsh ./knowledge-base/tools/task-alias.ps1 sync-all
pwsh ./knowledge-base/tools/task-alias.ps1 all
```

---

*Last updated: 2026-05-01*
