---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

> Adopted from `mattpocock/skills` at `5b15a47f2d7150f545fbcacbfe381787fc0230dc`; maintained locally from this point. Selected upstream changes ported from `61703f8` on 2026-12-17.

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet.

Use `ask_user_question` for each round when it is available. Ask up to four frontier questions together, with 2–4 concrete choices for each. Put your recommendation first and mark it recommended; the tool's free-form choice covers answers outside those options. Then wait for the user's answers before continuing. If the tool is unavailable, ask the same batch in chat:

```
❓ **Q1** - **<question title>**: <question body, including the choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, including the choices>

➡️ <your recommended answer>
```

Each round reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier before selecting the next batch. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, every fact looked up, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.
