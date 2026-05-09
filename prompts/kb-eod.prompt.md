---
agent: 'agent'
description: 'Generate an end-of-day progress summary for the current session'
documentType: 'prompt'
owner: 'knowledge-base'
phase: 'n/a'
appliesTo: 'all'
canonical: 'true'
version: '1.0'
supersedes: 'none'
---

You are generating an end-of-day progress summary. Load the EOD instructions now:

#file: [[eod-instructions|EOD Summary Instructions]]

Follow the rules and format defined in those instructions exactly. Output plain text only — no markdown formatting.

Based on the work done in this session, produce the summary now.
