---
name: research
description: Investigate research questions against primary sources. Use when the user wants a topic researched or docs/API facts checked; discuss findings in chat by default, without creating repo files.
---

> Adopted from `mattpocock/skills` at `3cca18b368ae95cdbdebbff572ccafa662551015`; maintained locally from this point. Selected upstream changes ported from `61703f8` on 2026-12-17.

Investigate against **primary sources** (official docs, source code, specs, first-party APIs). Follow each substantive claim back to the source that owns it; cite sources in the reply.

Discuss findings and options **in chat by default**. Research, open questions, and proposed options are not repo decisions. Record a decision in the repo only when the user explicitly asks to record it and confirms the choice and an action to take. If they request a research deliverable as a file, clarify its intended location and purpose before writing. Use a background agent, started with a fresh context window, when one is available and useful; otherwise research directly.
