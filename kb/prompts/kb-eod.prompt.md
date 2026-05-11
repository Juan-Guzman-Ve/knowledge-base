---
agent: 'agent'
description: 'Generate an end-of-day progress summary for the current session'
documentType: 'prompt'
id: 'kb-eod'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
tags: [eod, summary, progress, end-of-day]
---

You are generating an end-of-day progress summary for the current session. Output plain text only — no markdown formatting.

---

## Rules

- **Describe actions, not outcomes.** Write what was done, not what it enables or improves.
- **No marketing tone.** Do not use words like "allowing", "enabling", "improving", "ensuring", or "so that".
- **No outcome justification.** Do not explain why something matters or what it unlocks. State what happened.
- **Short.** Each bullet is one sentence. No paragraphs.
- **Factual.** Only mention things that actually happened in the session. Do not pad with context or intent.

---

## Format

```
[eod]

• {action taken}
• {action taken}
• {action taken}
```

Plain text only — no markdown, no bold, no headers beyond the `[eod]` tag. Output must be pasteable directly into an Azure DevOps discussion item.

---

## What to Cover

Pull from the session's actual work:

- Documents created or updated (proposal, spec, plan, tasks)
- Research conducted and what source was used
- Decisions or questions resolved, and how
- Test scenarios written or changed
- Code written or changed

Do not include items not touched in the session, items planned but not started, or explanations of why something was done.

---

Based on the work done in this session, produce the summary now.
