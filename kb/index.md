---
documentType: 'index'
id: 'knowledge-base-index'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [index, knowledge-base, entry-point]
---
# Knowledge Base

> This is the main entry point for all agents. Before executing any task, read this index to understand what resources are available and where to find them.
> Everything an agent needs — instructions, agent definitions, and skills — lives inside this knowledge base.

---

## Structure

```
knowledge-base/
├── index.md              ← you are here
├── routing.md            ← fast task-to-file routing table
├── instructions/         ← how to work: principles, conventions, workflows
├── agents/               ← who does what: agent roles and responsibilities
├── prompts/              ← executable slash commands for VS Code Copilot Chat
└── skills/               ← how to execute specific recurring tasks
```

---

## Authority Model

When files disagree, resolve ambiguity using this order:

1. **Instructions** — canonical rules and constraints
2. **Agents** — role interpretation and responsibility split
3. **Prompts** — executable orchestration of workflows

If there is a conflict between levels, the higher level wins.

---

## Instructions

Rules and conventions that apply to all agents across all tasks. Consult the instructions index to find the right file for any given situation.

→ [[instructions/index|Instructions Index]]

| File                    | Purpose                 |                                                                       |
| ----------------------- | ----------------------- | --------------------------------------------------------------------- |
| [[init-workflow         | Init Workflow]]         | How to initialize `copilot-instructions.md` for a repo that has none  |
| [[design-patterns       | Design Patterns]]       | Pattern selection guide — problem → pattern                           |
| [[principles            | Principles]]            | DRY, YAGNI, KISS, SOLID and more — the non-negotiables                |
| [[coding-style          | Coding Style]]          | Naming, functions, constants, error handling, generics                |
| [[research-instructions | Research Instructions]] | How to delegate research to subagents                                 |
| [[git-conventions       | Git Conventions]]       | Branching, commits, PRs                                               |
| [[testing-strategy      | Testing Strategy]]      | What to test, how to write tests, mocking strategy                    |
| [[project-structure     | Project Structure]]     | How to discover and respect repo structure                            |
| [[agent-prompting       | Agent Prompting]]       | How to brief and delegate tasks to subagents                          |
| [[feature-workflow      | Feature Workflow]]      | Spec-Driven Development — 5-phase feature process                     |
| [[load-feature          | Load Feature]]          | How to locate, load, and summarize an existing feature for resumption |
| [[spec-writing          | Spec Writing]]          | Template and rules for writing `spec.md`                              |
| [[context-compression   | Context Compression]]   | When and how to compress working context into `context/latest.md`     |
| [[document-governance   | Document Governance]]   | Authority model, metadata, link style, and consistency conventions    |

---

## Agents

Definitions for each agent in the team — role, responsibilities, hierarchy, and which instructions they follow.

→ [[agents/index|Agent Roster]]

| Agent                      | Role                 |                                                            |
| -------------------------- | -------------------- | ---------------------------------------------------------- |
| [[product-owner.agent      | Product Owner]]      | Owns the spec — defines what and why                       |
| [[staff-engineer.agent     | Staff Engineer]]     | Technical authority — architecture, code review, oversight |
| [[software-engineer.agent  | Software Engineer]]  | Plans features and breaks them into tasks                  |
| [[backend-developer.agent  | Backend Developer]]  | Implements backend tasks (C#/.NET, SQL)                    |
| [[frontend-developer.agent | Frontend Developer]] | Implements frontend tasks (TypeScript, Angular)            |
| [[qa-engineer.agent        | QA Engineer]]        | Owns test quality and validation                           |

---

## Prompts

Executable slash commands for VS Code Copilot Chat. Type the command directly in chat — no explanation required.

→ [[prompts/index|Prompts Index]]

| Command | What it does |
| --- | --- |
| [[prompts/kb-research.prompt|/kb-research]] | Research a technical topic using parallel subagents |
| [[prompts/kb-feature-context-save.prompt|/kb-feature-context-save]] | Compress and save feature context to `context/latest.md` |
| [[prompts/kb-feature-load.prompt|/kb-feature-load]] | Resume an existing feature — locate folder, load all documents, present status summary |
| [[prompts/kb-feature-start.prompt|/kb-feature-start]] | Start a new feature — create branch, scaffold feature folder and `proposal.md` |
| [[prompts/kb-bootstrap-repo.prompt|/kb-bootstrap-repo]] | Initialize a repository — scan, confirm stack, generate `copilot-instructions.md` and optional `.code-workspace` |
| [[prompts/kb-feature-spec.prompt|/kb-feature-spec]] | Draft `spec.md` from the approved `proposal.md` |
| [[prompts/kb-feature-plan.prompt|/kb-feature-plan]] | Draft `plan.md` from the approved `spec.md` |
| [[prompts/kb-feature-tasks.prompt|/kb-feature-tasks]] | Break the approved `plan.md` into `tasks.md` with test cases |
| [[prompts/kb-feature-implement.prompt|/kb-feature-implement]] | Execute approved tasks and produce `implementation.md` |
| [[prompts/kb-code-review.prompt|/kb-code-review]] | Staff Engineer code review of the current feature implementation |
| [[prompts/kb-eod.prompt|/kb-eod]] | Generate an end-of-day progress summary for the current session |

---

## Skills

Scoped instruction files for executing specific recurring tasks. Each skill defines a step-by-step execution guide for a particular type of work.

→ [[skills/index|Skills Index]]

| Skill | What it does |
|---|---|
| [[skills/get-azure-work-item.skill|Get Azure Work Item]] | Retrieve a backlog ticket by ID or title and present it in a standard format |
| [[skills/new-feature-branch.skill|New Feature Branch]] | Create a feature branch from `main` — confirms name, pulls latest, checks out new branch |
| [[skills/find-feature-folder.skill|Find Feature Folder]] | Locate a feature folder by ticket code or name fragment using `copilot-instructions.md` |

---

## Tooling

| Script | Purpose |
|---|---|
| `tools/validate-knowledge-base.ps1` | Validates naming drift, include directives, link targets, ownership contradictions, and key term typos |
| `tools/sync-skills.ps1` | Syncs exported skill copies from canonical files in `skills/` |
| `tools/task-alias.ps1` | Runs `validate-all`, `sync-all`, or `all` from a single command |
| `build/install-knowledge-base.ps1` | Installs this knowledge base into `~/.lore` |
| `build/install-knowledge-base-from-nuget.ps1` | Downloads package from NuGet and installs into `~/.lore` |
| `build/uninstall-knowledge-base.ps1` | Removes installed knowledge base from user profile |
| `build/pack-nuget.ps1` | Builds NuGet package from `knowledge-base.nuspec` |
| `tools/new-feature-branch.ps1` | Script used by the New Feature Branch skill — not invoked directly by agents |

---

## Quick Reference — Situation → Where to Look

| Situation                     | Go to                                                                                               |
| ----------------------------- | --------------------------------------------------------------------------------------------------- |
| Setting up a new machine      | [[docs/installation-flows|Installation Flows]]                                                     |
| Entering a repo with no setup | `/kb-bootstrap-repo` → [[init-workflow|Init Workflow]]                                                |
| Resuming an existing feature  | `/kb-feature-load` → [[load-feature|Load Feature]]                                          |
| Starting a new feature        | `/kb-feature-start` → [[feature-workflow|Feature Workflow]] → [[agents/index|Agent Roster]] |
| Writing the spec              | `/kb-feature-spec` → [[feature-workflow|Feature Workflow]]                                              |
| Writing the plan              | `/kb-feature-plan` → [[feature-workflow|Feature Workflow]] → [[design-patterns|Design Patterns]]       |
| Writing tasks                 | `/kb-feature-tasks` → [[feature-workflow|Feature Workflow]] → [[testing-strategy|Testing Strategy]]    |
| Implementing a feature        | `/kb-feature-implement` → [[feature-workflow|Feature Workflow]]                                               |
| Writing or reviewing code     | [[coding-style|Coding Style]] → [[principles|Principles]]                                         |
| Designing a solution          | [[design-patterns|Design Patterns]] → [[principles|Principles]]                                   |
| Researching a problem         | `/kb-research` → [[research-instructions|Research Instructions]]                                      |
| Writing tests                 | [[testing-strategy|Testing Strategy]]                                                              |
| Creating branches or commits  | [[git-conventions|Git Conventions]]                                                                |
| Delegating to a subagent      | [[agent-prompting|Agent Prompting]]                                                                |
| Working in an unfamiliar repo | [[project-structure|Project Structure]]                                                            |
| Compressing / saving feature context | `/kb-feature-context-save` → [[context-compression|Context Compression]]                                 |
| Fetching a backlog ticket     | [[skills/get-azure-work-item.skill|Get Azure Work Item]]                                           |
| I need the fastest path       | [[routing|Routing]]                                                                                  |

---

*Last updated: 2026-05-01*
