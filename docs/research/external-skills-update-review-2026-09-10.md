# External skills update review

> **Update applied 2026-09-10:** synced Matt, anti-slop, Herdr, and Cursor to the exact reviewed targets below. Herdr CLI was confirmed as 0.9.0. Already-current dmmulroy skills and adopted Apollo Rust were left untouched, as was adopted `grilling`. Refreshed vendor licenses and retained the nested Stylistic notices. The review below describes the pre-update state; no downstream lint installations or binaries were changed.

Checked **2026-09-10 (UTC)** against fresh upstream clones. This is a review only: no pins, skill files, installed binaries, or dependencies were changed. The previous `pinned-skills-update-review.md` remains a historical record of the August update.

## Summary

| Source | Repo commits since pin | Impact on our carried skills | Recommendation |
|---|---:|---|---|
| `mattpocock/skills` | 5 | All 24 vendored skills and adopted `grilling` unchanged; experimental `retro` added outside shipped set | No payload update needed |
| `dmmulroy/anti-slop` | 5 | 16 carried files, +1540/-64; three new rules and a substantially safer update workflow | Highest-value update; review lint policy and retain nested license |
| `dmmulroy/skills` | 0 | `bro`, `coding-standards` unchanged | No action |
| `herdrdev/herdr` | 110 to stable v0.9.0 | One carried file, +12/-5; remote-machine, prompt-delivery, and destructive-action safeguards | Update only with matching CLI/server capabilities |
| `cursor/plugins` | 15 | One carried file, +7/-20; `unslop` removes voice-injection guidance and adds clarity rules | Small, worthwhile update if the narrower editing policy is desired |
| `apollographql/skills` | 0 | Adopted `rust-best-practices` has no upstream changes | Preserve local manual-only policy |

Counts include merge commits. Herdr has another **25 commits after v0.9.0** on the checked default branch, but **no further changes to its skill**. None of the currently carried skills was removed or renamed.

## Scope, exact baselines, and method

The five entries in `vendor-manifest.json` are authoritative. Apollo is included separately because its adopted baseline is recorded in `skills/rust-best-practices/SKILL.md`. Adopted `grilling` is also reviewed, but is not a manifest-owned vendored skill.

| Source | Pin | Reviewed target |
|---|---|---|
| Matt | `5b15a47f2d7150f545fbcacbfe381787fc0230dc` | `3cca18b368ae95cdbdebbff572ccafa662551015` |
| anti-slop | `e8c4880471b23ab7f216fba7b27d173a6ef07d4c` | `065e52dc69d7876cd5c0eefedeec638be9264bee` |
| dmmulroy skills | `8603380821fee6a77c82639f364ce8fe4f5a92be` | Same |
| Herdr | `9eb521456ac0d19d3ab3d9d7cea3cca10baa8a4c` (`v0.8.2`) | `b99002ac99b09e00b4ca692436cb15a6b0d676f1` (`v0.9.0`) |
| Cursor | `efa2a531985e0a8084d36ff3cf87233be8a9f34b` | `7366ac128bdf95f45e6734f412b49a4031800169` |
| Apollo | `c288eb80629dd2309eed81f23d693f66a452d043` | Same |

Main-pinned vendors were compared to checked default HEAD. Herdr follows this repo's release-matching policy: GitHub's latest stable release API returned `v0.9.0`, published September 7. Its annotated tag object is not its commit: all comparisons use the peeled commit above. Default-branch Herdr was separately checked at `90e947a6e26e02f10ec7f1694c4eb5b78a86406b`.

We inspected Git history and whole carried directories, including references, assets, scripts, and agent shims. Every upstream file at each manifest pin matches its corresponding local copy. Adopted files are intentionally different; “unchanged upstream” does not mean those local adaptations equal upstream. Upstream source was inspected, not executed. This is not runtime or cross-harness validation.

## 1. Matt Pocock: no carried changes

[Full comparison](https://github.com/mattpocock/skills/compare/5b15a47f2d7150f545fbcacbfe381787fc0230dc...3cca18b368ae95cdbdebbff572ccafa662551015).

The [shipped plugin manifest](https://github.com/mattpocock/skills/blob/3cca18b368ae95cdbdebbff572ccafa662551015/.claude-plugin/plugin.json) still has **25 skills**: our **24 vendored skills plus adopted `grilling`**. There are no shipped additions, removals, or renames. Every carried directory is unchanged, not just its `SKILL.md`.

**Unchanged engineering skills:** `ask-matt`, `diagnosing-bugs`, `grill-with-docs`, `triage`, `improve-codebase-architecture`, `setup-matt-pocock-skills`, `tdd`, `to-spec`, `to-tickets`, `wayfinder`, `implement`, `prototype`, `research`, `domain-modeling`, `codebase-design`, `code-review`, `resolving-merge-conflicts`, `wizard`.

**Unchanged productivity skills:** `grill-me`, `handoff`, `teach`, `to-questionnaire`, `wait-what`, `writing-for-agents`; separately, adopted `grilling`.

### Changes elsewhere in the repo

Five files changed, +59/-3:

- New [in-progress `retro`](https://github.com/mattpocock/skills/blob/3cca18b368ae95cdbdebbff572ccafa662551015/skills/in-progress/retro/SKILL.md) and OpenAI shim. It is manual-only and reviews a coding session for improvements to the agent's environment: navigation, automated checks, coding standards, global instructions, tool economy, ineffective instructions, and information access. It reads session evidence, defaults to the current session, invokes `writing-for-agents`, and presents candidates in severity order. It recommends keeping implementation context lean and putting standards enforcement in review.
- A subsequent `retro` commit improves its description and discovery in `skills/in-progress/README.md`; another adds the information-access category.
- `scripts/link-skills.sh` stops linking `misc/` into local skill directories; `CLAUDE.md` follows that change.

**Decision:** `retro` is interesting but remains excluded by our vendoring policy for `in-progress/`. Do not add it automatically or overwrite our structured-question adaptation of `grilling`. No license changes.

## 2. anti-slop: major carried update

[Full comparison](https://github.com/dmmulroy/anti-slop/compare/e8c4880471b23ab7f216fba7b27d173a6ef07d4c...065e52dc69d7876cd5c0eefedeec638be9264bee). Repository-wide: **38 files, +3274/-108**. Our carried directory: **16 files, +1540/-64**. The distinction matters: upstream tests and source copies are not all part of the skill bundle.

### New generic rules

| Rule | New enforcement | Limits and migration implications |
|---|---|---|
| `no-array-filter-map` | Reports adjacent `filter().map()` **and** `map().filter()` on receivers with locally recognized array evidence | Does not infer arbitrary receiver types. Suggests lazy iterator helpers only on supported runtimes, or a single transformation. Preserve callback ordering, indexes, sparse-array behavior, `thisArg`, and filter semantics; do not mechanically rewrite. No automatic semantic fix is declared. |
| `no-reduce-accumulator-copy` | Reports supported non-spread copies of an inline `reduce`/`reduceRight` accumulator: `Object.assign({}, acc, ...)`, `Array.from(acc)`, and recognized array accumulator `concat`, `slice`, `toSpliced`, `toSorted`, `toReversed`, or `with` calls | Addresses growing-copy/quadratic work. Resolves bindings and supported constant aliases rather than identifier spelling alone. Mutating a fresh locally owned accumulator and copying individual input items remain allowed. Named callbacks, indirect helpers, and nested accumulator properties are not comprehensively analyzed. No automatic semantic fix is declared. |
| `require-readable-spacing` | Adds structural blank lines between top-level statements, around declarations and multiline bindings, before control flow/returns, and after block-like statements | Whitespace autofix. Keeps consecutive imports, short local bindings, and overload signatures/implementation grouped; does not collapse existing blank lines. Uses fixed policy, not configurable user options. Check formatter compatibility and repeated-fix stability. |

Fresh installation now also enables native **`oxc/no-accumulating-spread`** at error level alongside the three new custom rules. The native rule covers accumulator spreads; the custom accumulator rule complements it with supported non-spread copies. Existing installations should not silently enable every new rule.

Sources: [array rule](https://github.com/dmmulroy/anti-slop/blob/065e52dc69d7876cd5c0eefedeec638be9264bee/skills/install-anti-slop/assets/anti-slop/rules/no-array-filter-map.ts), [accumulator rule](https://github.com/dmmulroy/anti-slop/blob/065e52dc69d7876cd5c0eefedeec638be9264bee/skills/install-anti-slop/assets/anti-slop/rules/no-reduce-accumulator-copy.ts), [spacing rule](https://github.com/dmmulroy/anti-slop/blob/065e52dc69d7876cd5c0eefedeec638be9264bee/skills/install-anti-slop/assets/anti-slop/rules/require-readable-spacing.ts).

### Existing-installation updates are now a first-class workflow

Previously this was primarily an installer with brief migration advice and a warning before using `--force`. Now its description explicitly triggers for updates/upgrades, and [the skill](https://github.com/dmmulroy/anti-slop/blob/065e52dc69d7876cd5c0eefedeec638be9264bee/skills/install-anti-slop/SKILL.md) routes existing installations to a new 101-line [update procedure](https://github.com/dmmulroy/anti-slop/blob/065e52dc69d7876cd5c0eefedeec638be9264bee/skills/install-anti-slop/references/update.md):

1. Locate active entry points through lint configuration, including renamed/relocated copies. Preserve staged, unstaged, and untracked work in a recoverable backup outside the destination. Do not automatically reset, stash, clean, or commit.
2. Distinguish reconfiguration from source upgrades. If an update was requested but no installation is found, confirm the target rather than silently installing.
3. Stage incoming code separately; never run the installer against the live installation for an update. Record its exact identity; the bundled copy is not automatically “latest.”
4. Recover pristine **base**, **local**, and **incoming** snapshots. A version, timestamp, digest, or current modified local copy does not establish a recoverable base.
5. With a known base, reconcile three-way changes, preserving local-only policy and asking about conflicts/deletions. Without a base, conservatively port understood fixes, preserve unexplained differences, and do not claim a three-way merge.
6. Preserve configuration, disabled rules, overrides, Effect opt-in choices, local tests, and exports. Get approval for new-rule severities unless enabling all new rules was already requested. Change dependencies only as required by adopted code or user scope.
7. Test both upstream behavior and retained local behavior. A vendored directory excluded from application lint is not thereby tested. Fetch relevant upstream tests or add focused cases when the bundle lacks them. Application cleanup still requires authorization.
8. Record applied, retained, and pending changes plus source/base identity. A partial port must not advance the baseline as though the entire tree matches upstream. Keep backups until acceptance.

Fresh installation also gets explicit completion criteria, provenance recording beside the installed entry point, and spacing-fix → formatter → lint → repeated stability checks when cleanup is authorized. Matching `oxlint`/`@oxlint/plugins` versions remain required; no new Stylistic runtime package is needed.

**Ownership distinction:** our repository still replaces pristine vendored *skill bundles* according to `VENDORING.md`. The new update procedure governs the downstream project's *installed, potentially customized lint plugin*. These are different ownership boundaries, not a reason to overwrite a customized downstream installation.

### Refactor, packaging, tests, and licenses

- `no-known-value-widening`, `no-module-mocking`, and `shared/reflect-method` now import the same scope walker from new `shared/scope.ts`. The extracted walk is identical to the previous duplicated logic: **refactoring, not evidence of a new resolution bug fix**.
- New `shared/array-method.ts` supplies syntax-wrapper handling, static method recognition, array evidence, binding resolution, and cycle protection for the performance rules.
- The generic entry point exports/registers the three new rules. The installer script and Effect plugin are unchanged, as are the other existing rule implementations.
- The spacing rule bundles ESLint Stylistic's adapted padding implementation, AST helper, declarations, license, and provenance. Its [UPSTREAM.md](https://github.com/dmmulroy/anti-slop/blob/065e52dc69d7876cd5c0eefedeec638be9264bee/skills/install-anti-slop/assets/anti-slop/vendor/eslint-stylistic/UPSTREAM.md) pins `435c3ea0fd26a5fef9042c4b36b6e165fbbf8d08`. Preserve **both OpenJS Foundation and ESLint Stylistic MIT notices** in the nested `LICENSE`; anti-slop's root license is unchanged. No Stylistic, ESLint, TypeScript-ESLint, or additional parser runtime dependency is introduced.
- Repository-only `scripts/sync-skill-assets.mjs` now copies non-test files of all extensions rather than only `.ts`, so license/provenance files travel with the bundle. The root lint configuration and README document new rules. `package.json` adds new rule tests and native CLI spacing tests to the test command; this diff does not change dependency versions.
- Upstream adds exact-fix, comment/overload, CLI loading, and repeated-fix tests for spacing plus performance-rule tests. These are source evidence, **not tests run in this review**. The bundled provenance explicitly does not claim complete Stylistic test-suite conformance.

**Recommendation:** prioritize this update, but separately approve lint policy changes in consuming projects. Copy the complete bundle, including `references/update.md` and nested notices. Validate registered-plugin behavior and formatter stability before rollout.

## 3. Herdr: stable v0.9.0 safety and multi-machine guidance

[Release comparison](https://github.com/herdrdev/herdr/compare/9eb521456ac0d19d3ab3d9d7cea3cca10baa8a4c...b99002ac99b09e00b4ca692436cb15a6b0d676f1), [target skill](https://github.com/herdrdev/herdr/blob/b99002ac99b09e00b4ca692436cb15a6b0d676f1/skills/herdr/SKILL.md), [release changelog](https://github.com/herdrdev/herdr/blob/b99002ac99b09e00b4ca692436cb15a6b0d676f1/CHANGELOG.md).

All skill changes are in the release commit. The small +12/-5 line count hides substantial changes because several paragraphs are long:

| Area | Before → after |
|---|---|
| Discovery | Adds `herdr machine` to the safe discovery commands. |
| Completion states | Previously connected `idle`/`done` directly to a focused UI seeing the tab. Now both mean input-ready; CLI/API use server seen state, while each TUI independently tracks viewed completions. Badges can legitimately disagree. Explicit focus marks seen; reads do not. |
| Machine identity | New warning: pane IDs and agent names are server-scoped and may collide across saved machines. Choosing a machine in the UI does not retarget commands in an existing pane. Run on the intended host with explicit session context and rediscover IDs. |
| Machine profiles | `machine list` is saved profiles, not a cross-machine pane inventory; use JSON for scripts. Add/remove/enable/disable only when asked. Removing a profile disconnects the client without stopping remote sessions. `machine add` defaults to the remote default session unless `--remote-session` is specified. Incompatible-server replacement requires consent, defaults to No, and is distinct from experimental handoff. |
| Prompt submission | Successful submission now means prompt text and Enter were both written as one ordered submission, not that a turn actually started. Windows Codex submission delay scales with prompt size. |
| Prompt activity gate | With `--wait`, a non-working agent must show `working` or `blocked` within five seconds after submission; unrelated idle/done/session changes no longer satisfy the gate. The caller timeout includes submission time and can expire first. After activity, no supplied timeout means indefinite settled-state waiting. Waiting still tracks lifecycle, not a uniquely identified turn. |
| Retry safety | A timeout or stalled result does not prove the prompt was undelivered. Inspect state/output first; do not blindly resubmit. Existing blocked-dialog protection remains. |
| Destructive actions | `workspace close --group` also closes linked worktree workspaces; never add it merely to bypass `workspace_group_close_required`. |
| Repository trust | `--trust-repository` grants per-request Git trust and requires user verification; it is not a routine retry flag. |
| Version skew | Check `herdr status` before relying on new server features. Client/server versions can differ. A missing method is not permission to stop or upgrade a server. |

### Broader product changes, separate from our one-file payload

The v0.9.0 changelog describes saved SSH machines in one window, independent multi-client views, client-side TUI rendering, compatible client/server upgrades, Muse detection, theme/sidebar options, reduced idle scrollback memory, graphics enabled by default, explicit workspace-group closure, and lifecycle subscriptions starting with live events rather than replayed history. It removes single-process `--no-session` mode.

Fixes span prompt submission and activity waits, agent detection (Claude, Codex, Copilot, Oh My Pi, OpenCode), recent-pane reads, clipboard/selection and mouse behavior, SSH detach/resize, worktrees and Git trust, shutdown session preservation, Windows input/install/integrations, WSL image paste, and Nix/Termux installation handling. The linked immutable changelog provides individual issue references; the complete commit inventory is below.

Default HEAD `90e947a6e26e02f10ec7f1694c4eb5b78a86406b` is **135 commits after our pin**, or **25 after v0.9.0**. [Post-release compare](https://github.com/herdrdev/herdr/compare/b99002ac99b09e00b4ca692436cb15a6b0d676f1...90e947a6e26e02f10ec7f1694c4eb5b78a86406b). The skill directory is identical between the release and this HEAD. Product activity is not additional skill drift.

**Recommendation:** sync the stable skill alongside the installed Herdr version, not independently. Check both `herdr --version` and server capabilities via `herdr status` before rollout. This audit did not run or upgrade Herdr. Apache-2.0 license unchanged.

## 4. Cursor `unslop`: narrower editing, clearer prose

[Repository comparison](https://github.com/cursor/plugins/compare/efa2a531985e0a8084d36ff3cf87233be8a9f34b...7366ac128bdf95f45e6734f412b49a4031800169), [target skill](https://github.com/cursor/plugins/blob/7366ac128bdf95f45e6734f412b49a4031800169/pstack/skills/unslop/SKILL.md). Only commit `e8d856f` touches our carried skill in the 15-commit range.

### Every carried change

- The purpose narrows from removing AI patterns **and adding human voice** to removing AI patterns only.
- Removes the “Add soul” process step and entire section. It no longer tells the editor to inject opinions, first-person reactions, deliberate messiness, rhythm variation, or evocative specificity. Preserving meaning and intended tone remains.
- Removes five rules: **1 puffery, 2 name-dropping, 4 promotional language, 6 formulaic challenges, and 21 cutoff disclaimers**. Those patterns are no longer explicitly checked by this skill, though some overlap with remaining rules.
- Adds an explanation that rule numbers are stable identifiers used by other skills, so removed rules leave gaps.
- Rule 13 still bans em dashes and parenthetical/en-dash substitutes, but removes the rationale claiming these punctuation choices are AI tells. Its operational restriction is unchanged.
- Adds **32, mannered prose**: replace aphorisms, rhetorical fragments, personified code, figurative verbs, and stock flourishes with literal wording.
- Adds **33, over-compression**: restore articles and verbs, avoid cryptic arrows/abbreviations and verbless fragments, and write full sentences rather than forcing readers to decode shorthand.
- Frontmatter, including manual-only `disable-model-invocation: true`, is unchanged. No new scripts or dependencies.

### Changes elsewhere in Cursor's repository

- New **Advisor** plugin for Grok 4.6 consultations at checkpoints, followed by a hook-path fix using `CURSOR_PLUGIN_ROOT`.
- New **Grok Voice** plugin with `add-voice`, `add-dictation`, `add-read-aloud`, and `debug-voice`, followed by a logo addition.
- New third-party **Attio**, **Hunter** (API-key header auth), and **Gamma** plugins.
- Broader pstack changes cover density/mannered prose, two new principle leaves, punctuation changes across other skills, version 0.15.0/docs counts, and evidence-or-label requirements. The last item does **not** change `unslop` itself in this range.
- pstack logo compression and unrelated plugin assets/manifests/licenses.

**Recommendation:** a small update with a meaningful editorial-policy tradeoff: less invented personality and clearer sentences, but five fewer explicit checks. Retain manual-only invocation. Our pstack MIT license is unchanged; new unrelated plugin licenses are not part of this sync.

## 5. dmmulroy skills and adopted Apollo Rust

- [`dmmulroy/skills`](https://github.com/dmmulroy/skills/commit/8603380821fee6a77c82639f364ce8fe4f5a92be): checked default HEAD equals our pin. No commits, payload changes, new upstream skills, or license changes since that baseline. `bro` and `coding-standards` need no update.
- [`apollographql/skills`](https://github.com/apollographql/skills/commit/c288eb80629dd2309eed81f23d693f66a452d043): checked default HEAD equals the adopted baseline. No upstream changes to the Rust skill or its nine handbook chapters. Our local adoption notice, manual-only frontmatter, shorter description, and Rust 1.96+ compatibility declaration (upstream says 1.70+) remain intentional and must not be overwritten. MIT notice retained.

## Update order and verification limits

1. **anti-slop:** sync the skill bundle in a separate reviewed change, including license/provenance and the new update reference. In downstream projects, use the new conservative merge workflow and explicitly approve new lint rules. Test the rules and formatter interaction before claiming compatibility.
2. **Herdr:** coordinate skill and binary/server versions. Never stop a server or replace a running installation merely to make a skill update possible.
3. **unslop:** accept or decline the changed writing policy, then copy the one file if desired.
4. **Matt, dmmulroy skills, Apollo:** no payload update needed. Do not auto-import experimental `retro` or replace adopted skills.

All findings are source/history observations. We did not install dependencies, execute upstream installers, run upstream test suites, or exercise new commands. Consequently these recommendations are not claims of runtime verification. Pins and skills remain unchanged.

## Evidence appendix

The following inventory is generated from the checked local Git objects. It records exact compare links, ancestry checks, changed carried files, and every commit in each reviewed range, including merges. Herdr post-release history is separate from its release-matched update target.

### mattpocock/skills

[Immutable compare](https://github.com/mattpocock/skills/compare/5b15a47f2d7150f545fbcacbfe381787fc0230dc...3cca18b368ae95cdbdebbff572ccafa662551015). Ancestry verified. 5 commits.

Changed carried paths:

```text
(none)
```

- [`8fa18865`](https://github.com/mattpocock/skills/commit/8fa188659c5f102894807854bed9d2eee4a711f4) feat: add initial retro skill and OpenAI agent configuration
- [`3ec8e239`](https://github.com/mattpocock/skills/commit/3ec8e2399438cd5603324df8263acf3b64cf69b8) feat: update retro skill description and add to README
- [`6654f6b6`](https://github.com/mattpocock/skills/commit/6654f6b60cd9d5be8b54c6fafe44346dabeb3b76) feat: add 'Information access' category to retrospective skill for improved agent insights
- [`8666e05d`](https://github.com/mattpocock/skills/commit/8666e05d641f6922993616e92c0cf54a85080bd7) link-skills: stop linking misc/ into local skill directories
- [`3cca18b3`](https://github.com/mattpocock/skills/commit/3cca18b368ae95cdbdebbff572ccafa662551015) Merge pull request #1025 from mattpocock/chore/link-skills-exclude-misc

### dmmulroy/anti-slop

[Immutable compare](https://github.com/dmmulroy/anti-slop/compare/e8c4880471b23ab7f216fba7b27d173a6ef07d4c...065e52dc69d7876cd5c0eefedeec638be9264bee). Ancestry verified. 5 commits.

Changed carried paths:

```text
M	skills/install-anti-slop/SKILL.md
M	skills/install-anti-slop/assets/anti-slop/index.ts
A	skills/install-anti-slop/assets/anti-slop/rules/no-array-filter-map.ts
M	skills/install-anti-slop/assets/anti-slop/rules/no-known-value-widening.ts
M	skills/install-anti-slop/assets/anti-slop/rules/no-module-mocking.ts
A	skills/install-anti-slop/assets/anti-slop/rules/no-reduce-accumulator-copy.ts
A	skills/install-anti-slop/assets/anti-slop/rules/require-readable-spacing.ts
A	skills/install-anti-slop/assets/anti-slop/shared/array-method.ts
M	skills/install-anti-slop/assets/anti-slop/shared/reflect-method.ts
A	skills/install-anti-slop/assets/anti-slop/shared/scope.ts
A	skills/install-anti-slop/assets/anti-slop/vendor/eslint-stylistic/LICENSE
A	skills/install-anti-slop/assets/anti-slop/vendor/eslint-stylistic/UPSTREAM.md
A	skills/install-anti-slop/assets/anti-slop/vendor/eslint-stylistic/padding-line-ast.ts
A	skills/install-anti-slop/assets/anti-slop/vendor/eslint-stylistic/padding-line-between-statements.ts
A	skills/install-anti-slop/assets/anti-slop/vendor/eslint-stylistic/padding-line-options.d.ts
A	skills/install-anti-slop/references/update.md
```

- [`4fdfa660`](https://github.com/dmmulroy/anti-slop/commit/4fdfa660faa16bbb6b8cdce80bf0b6424da87c1d) refactor: share resolveVariable scope walk
- [`95a56e5d`](https://github.com/dmmulroy/anti-slop/commit/95a56e5d24fb3d849673c2d51eb0908b8bd2d33b) Add array performance rules and safe vendored upgrade guidance
- [`5a4b7596`](https://github.com/dmmulroy/anti-slop/commit/5a4b759644c92da7870ebeac37aaff9c34453f1a) feat: vendor autofixable readable spacing rule
- [`faf1fbd2`](https://github.com/dmmulroy/anti-slop/commit/faf1fbd20e07b05721bc21762d76172d6293759e) Merge pull request #43 from dmmulroy/feat/readable-spacing
- [`065e52dc`](https://github.com/dmmulroy/anti-slop/commit/065e52dc69d7876cd5c0eefedeec638be9264bee) Merge pull request #41 from akshaypal912/fix/share-resolve-variable-scope

### dmmulroy/skills

[Immutable compare](https://github.com/dmmulroy/skills/compare/8603380821fee6a77c82639f364ce8fe4f5a92be...8603380821fee6a77c82639f364ce8fe4f5a92be). Ancestry verified. 0 commits.

Changed carried paths:

```text
(none)
```


### herdrdev/herdr

[Immutable compare](https://github.com/herdrdev/herdr/compare/9eb521456ac0d19d3ab3d9d7cea3cca10baa8a4c...b99002ac99b09e00b4ca692436cb15a6b0d676f1). Ancestry verified. 110 commits.

Changed carried paths:

```text
M	skills/herdr/SKILL.md
```

- [`b5c4a017`](https://github.com/herdrdev/herdr/commit/b5c4a0176e9183924df552eb8aecb94ed5f9e732) docs: update website manifest for v0.8.2
- [`4ace235d`](https://github.com/herdrdev/herdr/commit/4ace235de0ccfa5ebf4619de4e922a62889f7038) docs: publish preview documentation
- [`4d17957c`](https://github.com/herdrdev/herdr/commit/4d17957c43938ef49aaf395fa8ff954c604e0e35) fix: strip ansi sequences from tab bar status (#3003)
- [`52960ea5`](https://github.com/herdrdev/herdr/commit/52960ea5b6ee5d194d38cb1484c8bbed2f8bba98) fix(input): preserve mouse forwarding through handoff (#3002)
- [`1b566016`](https://github.com/herdrdev/herdr/commit/1b56601630c8de3825f18b37cfb4988ba87127f9) fix: honor mouse capture config in terminal attach (#2995)
- [`7d35ebe7`](https://github.com/herdrdev/herdr/commit/7d35ebe7c4d8eec960b30216829e7247d628f423) fix: synchronize plugin pane pwd (#2985)
- [`ffc4e263`](https://github.com/herdrdev/herdr/commit/ffc4e263168f9e81d5bbc14db4b16ca9818d684a) fix: add claude screen activity fallbacks
- [`9d7b6c24`](https://github.com/herdrdev/herdr/commit/9d7b6c24c4d251a62a861f37c2c394078e083ca8) fix(windows): detect cursor bundled node process (#3034)
- [`9f98c150`](https://github.com/herdrdev/herdr/commit/9f98c150012a799ee0867afc5cccb77e7f0b4287) ci: support immutable preview releases
- [`ace91050`](https://github.com/herdrdev/herdr/commit/ace910501c4a1acbb1a288ca70522bf34ecf5d3a) chore: remove akbash maintainer authority
- [`2c042bb2`](https://github.com/herdrdev/herdr/commit/2c042bb2ce845ca4c7fbe03df3e7eb041abd0252) test: use native path in docs parity assertion (#3043)
- [`d9f6d1c5`](https://github.com/herdrdev/herdr/commit/d9f6d1c51bcd8dd1fb32a38eace8cc01117be757) chore: pin kennel maintainer identities
- [`7c5c410b`](https://github.com/herdrdev/herdr/commit/7c5c410bb8345c4d11cda5aa15c24ea800ee748a) chore: keep kennel authority private
- [`624dfd47`](https://github.com/herdrdev/herdr/commit/624dfd4796559042ec13ccf4d4b54374902ab81d) fix(graphics): isolate oversized kitty images (#3035)
- [`8fe09d5d`](https://github.com/herdrdev/herdr/commit/8fe09d5ddf77da5c377760682b33b386ebc37640) fix: preserve multiline paste in terminal attach (#3056)
- [`f72a5ef9`](https://github.com/herdrdev/herdr/commit/f72a5ef99e2fbfed49eb739c4fffb0c273656d0b) fix: keep background Claude MCP tasks working (#3094)
- [`2d5f91dd`](https://github.com/herdrdev/herdr/commit/2d5f91dd0c2b4c7aa0a8c1d0666b0b0645ec7f9f) fix: match generated characters in prefix bindings (#3085)
- [`26628b6a`](https://github.com/herdrdev/herdr/commit/26628b6a8b0357384f74c46c62264e93b15a9bb5) fix: publish Claude MCP detection manifest
- [`81864e51`](https://github.com/herdrdev/herdr/commit/81864e516a55f8cea5490f28e0b93531703cf1ec) docs: document macos keychain launch context
- [`25e35f07`](https://github.com/herdrdev/herdr/commit/25e35f079e5147b52a696e72e87df92108febf93) fix: preserve focus after background worktree removal (#3099)
- [`1c76079f`](https://github.com/herdrdev/herdr/commit/1c76079f8b9494ec1c971c80fda34c116ecb89dd) fix: copy selections before delayed mouse release (#3102)
- [`c714e4c2`](https://github.com/herdrdev/herdr/commit/c714e4c20e3272c21722a6f083fc2d592c244385) fix: clear Windows Terminal identity in panes (#3127)
- [`1d604329`](https://github.com/herdrdev/herdr/commit/1d604329b0ded93d18fd6b27f72c7473d1fee20f) fix(windows): preserve non-us shifted text (#3055)
- [`db6f301f`](https://github.com/herdrdev/herdr/commit/db6f301f1301d85ca7a4271363760836f53ac0d0) feat: add per-mode theme overrides (#2324)
- [`c9601b93`](https://github.com/herdrdev/herdr/commit/c9601b9396532a552679328c8f0804d52909bc84) fix(windows): add local cmd installer bootstrap (#3133)
- [`20a500a7`](https://github.com/herdrdev/herdr/commit/20a500a7f3fa272326418312e3b57107ee96f0c4) fix(api): start lifecycle subscriptions from live events (#3134)
- [`2bbb7c91`](https://github.com/herdrdev/herdr/commit/2bbb7c9172dafe3d77be970767e22dbd7c53c960) fix: keep omp panes working through scheduled continuations (#3122)
- [`d6dae883`](https://github.com/herdrdev/herdr/commit/d6dae88345d24b8e468f63faad6a09173d2cbeac) fix: serve a google-eligible favicon
- [`7d56b4c5`](https://github.com/herdrdev/herdr/commit/7d56b4c51b046a5d477439bcea4512339f8841aa) fix(graphics): batch kitty image row lifecycle (#3166)
- [`cafd9e5d`](https://github.com/herdrdev/herdr/commit/cafd9e5dd0e59ecc7551ae066c737f23573460a7) fix: refresh shared agent manifest caches (#3204)
- [`0e548bcf`](https://github.com/herdrdev/herdr/commit/0e548bcf72671e6e6e661e90192bcb7f2f442032) fix: report agent explain file errors as json (#3023)
- [`6e8b138d`](https://github.com/herdrdev/herdr/commit/6e8b138d0f7d7d695530657a6d8dc475bd3fba2b) fix: keep wayland clipboard copies responsive (#3015)
- [`9ff467bd`](https://github.com/herdrdev/herdr/commit/9ff467bda4aa0fcb79ccb4a04392b63e37ce7f37) fix: route osc 8 file links to plugin handlers (#2942)
- [`13df1da9`](https://github.com/herdrdev/herdr/commit/13df1da9837d895b8e0d6bd50ea9fa37e76f525c) docs: move changelog curation to release prep
- [`da5357d2`](https://github.com/herdrdev/herdr/commit/da5357d23f8450d4609f72d079876d7d439ef5a0) fix(cli): accept reordered agent report arguments (#2928)
- [`d79fd746`](https://github.com/herdrdev/herdr/commit/d79fd746a96ddb5642939c9727baefce642d78e6) fix: require explicit workspace group close (#3206)
- [`7b675f42`](https://github.com/herdrdev/herdr/commit/7b675f42af35508eab66ac42fe1598628597a893) feat(detect): add muse agent with generic Pick blocked detection (#2489)
- [`f457cff4`](https://github.com/herdrdev/herdr/commit/f457cff4f2648eee85d176f8a41861241d4e8428) fix: ignore codex weak blockers above the current prompt (#3339)
- [`c5051933`](https://github.com/herdrdev/herdr/commit/c5051933f812a07e8014cd11dde2e2caac3af84c) fix: ignore cursor events in claude hooks (#3342)
- [`13a9f640`](https://github.com/herdrdev/herdr/commit/13a9f6402fb77a31499bf758b56ca42b79936706) ci: restrict release workflows to canonical repository
- [`095f1337`](https://github.com/herdrdev/herdr/commit/095f1337d6502081658973ae3487dee8c6b34e1a) fix: trust worktree repositories per request (#3344)
- [`82e6a80e`](https://github.com/herdrdev/herdr/commit/82e6a80eb3ae39fb3d3ebd4d1fed19389767e605) fix: keep OSC evidence through first agent acquisition (#3326)
- [`c2637dc1`](https://github.com/herdrdev/herdr/commit/c2637dc182ddc5425108824d5ed15d24ce38c4e3) fix: handle associated text on special keys (#3350)
- [`f807b697`](https://github.com/herdrdev/herdr/commit/f807b697353cfa00aa912c7cde4830e863001cf5) fix: detect claude mcp elicitation dialogs as blocked (#3383)
- [`03ce02e1`](https://github.com/herdrdev/herdr/commit/03ce02e1a7c04426a2881962da661c46e389e8bf) fix: reject oversized git ref files in workspace status reads (#3373)
- [`3a379262`](https://github.com/herdrdev/herdr/commit/3a3792622e59c7f2dc20f9c0236167161e4a5035) fix: report the foreground group leader's cwd, not a descendant's (#3386)
- [`4a3b04f5`](https://github.com/herdrdev/herdr/commit/4a3b04f59ba3b7d8a15cea187b23e1e80c343b0c) fix: encode antigravity windows hook command (#3352)
- [`2290257a`](https://github.com/herdrdev/herdr/commit/2290257acb2085ce6842ba5c7e3ca50c3ba64f02) fix: detect copilot background agents as working (#3403)
- [`4dd9aa5e`](https://github.com/herdrdev/herdr/commit/4dd9aa5ed4fb8a86ee798d1d5e3bc46ce5fabac2) ci: trigger ai reviews and add maintainer
- [`0cbd1a5a`](https://github.com/herdrdev/herdr/commit/0cbd1a5aa847ab767334938e3bc858c68e613d70) fix: make test-one work on Windows (#3442)
- [`b1ff4582`](https://github.com/herdrdev/herdr/commit/b1ff4582e9688f52ffb943cfa8bee4871ae122e4) fix(windows): detect pi bundled cli (#3207)
- [`69585b01`](https://github.com/herdrdev/herdr/commit/69585b01d0297b50e302c98f883d705dec92834d) test: stabilize headless metadata expiry check (#3453)
- [`d2cb0961`](https://github.com/herdrdev/herdr/commit/d2cb0961663582a5069b1528edb93a9a8b23e1bc) docs: publish preview documentation
- [`ef2674ba`](https://github.com/herdrdev/herdr/commit/ef2674bab8a3b38984578473c1a80589ebcbb333) fix(windows): enable mouse reporting over openssh (#3461)
- [`5158adab`](https://github.com/herdrdev/herdr/commit/5158adab10b6dcfea9370782043392f80fa0643c) fix(windows): launch powershell agent shims with arguments (#3455)
- [`b54a78aa`](https://github.com/herdrdev/herdr/commit/b54a78aa510b87d1e3b56c619b72eaeb59e4a2a1) ci: trigger private website deploys
- [`8a6d6973`](https://github.com/herdrdev/herdr/commit/8a6d697308162874a236c84aac0b0f8c7ac01f83) refactor: separate website presentation from runtime
- [`207be3c7`](https://github.com/herdrdev/herdr/commit/207be3c771d281baae6e5fa0fb74be9a056e97a2) refactor: render the shell in the client (#3487)
- [`dbc398f5`](https://github.com/herdrdev/herdr/commit/dbc398f580d1da6c336c6837a60b7e0710501d6d) test: allow slow documentation snapshot fixtures
- [`facf0aaf`](https://github.com/herdrdev/herdr/commit/facf0aafca011d147e798ad37e83799bdd29b75e) fix(windows): parse openssh mouse reports with physical escape (#3502)
- [`e2b85c73`](https://github.com/herdrdev/herdr/commit/e2b85c73615b37a483eefa839923d9aff8e629b3) fix(nix): fetch crates from static CDN (#3504)
- [`56161969`](https://github.com/herdrdev/herdr/commit/5616196942cbe752cc0659b9bd0fb616b2a6ed5c) fix(windows): reject malformed process environments (#3500)
- [`da8c7b05`](https://github.com/herdrdev/herdr/commit/da8c7b05f9ef7898cfb7494989df8a533b947bb9) fix(windows): recognize durable wmi daemon jobs (#3507)
- [`98307c50`](https://github.com/herdrdev/herdr/commit/98307c509e9688575d006b47d26d0db561cda0a4) fix(build): guide users when zig is missing (#2281)
- [`99c23cd1`](https://github.com/herdrdev/herdr/commit/99c23cd1ea7468bd3661f6483c7105396503b417) fix(windows): preserve native pane key identity (#3503)
- [`0032c3b4`](https://github.com/herdrdev/herdr/commit/0032c3b42751b6da9c5b1a91546b3c1a425d67f1) fix(windows): preserve remote multiline paste (#3282)
- [`18e69891`](https://github.com/herdrdev/herdr/commit/18e69891dca486d669a584facd80644bb51f54a2) fix(windows): keep openssh mouse input draining (#3512)
- [`cc88b3b8`](https://github.com/herdrdev/herdr/commit/cc88b3b8e5bb9f7d9f23ed6ae85a52fd7b5b9ed6) feat: add stable client endpoint compatibility (#3509)
- [`6c0bb273`](https://github.com/herdrdev/herdr/commit/6c0bb273d5d5405a00985621b17e36f8b4d64609) feat: support independent multi-client tab views (#3526)
- [`8633a398`](https://github.com/herdrdev/herdr/commit/8633a398e653eee47b375c963996c78a8a14aa48) fix: reliably submit delayed agent prompts (#3506)
- [`d08e4468`](https://github.com/herdrdev/herdr/commit/d08e44686d8b19bd9555cc99ec9068d9fde05f16) fix(client): detach when terminal geometry is unavailable (#3531)
- [`da49cb8a`](https://github.com/herdrdev/herdr/commit/da49cb8a9dac6facc8f77671376914ee0ef47291) fix: preserve mouse selection during pane output (#3538)
- [`987b070f`](https://github.com/herdrdev/herdr/commit/987b070fbfa187e85009b45cd7e208fc6175ff6a) fix: stop treating claude background shells as working (#3468)
- [`5a2dee70`](https://github.com/herdrdev/herdr/commit/5a2dee700eeeea68267a4d16777307632f77172f) fix(windows): remove worktrees with active agent panes (#3532)
- [`e22cba35`](https://github.com/herdrdev/herdr/commit/e22cba35ef7b405758097a5f9436aae8fb4caaf0) fix: keep direct graphics bound to its client (#3549)
- [`45484aab`](https://github.com/herdrdev/herdr/commit/45484aab84430ac2b18c7bbf44aba15f2b039677) fix: include short viewport output in recent reads (#3448)
- [`2ae8b91c`](https://github.com/herdrdev/herdr/commit/2ae8b91ca5919c26df7ce779b0e9a5dd98b769ae) fix(windows): preserve dead-key composition in kitty panes (#3548)
- [`94f6d9c0`](https://github.com/herdrdev/herdr/commit/94f6d9c0d9bb9cf9ffae99d8bbfb09e9bf2fc9e0) fix: reveal newly focused spaces in the sidebar (#3554)
- [`9a2a7af5`](https://github.com/herdrdev/herdr/commit/9a2a7af5402f2bc67ab24c8b4c14c6dd20a43bb2) perf: compress idle terminal scrollback (#3556)
- [`0f8ad128`](https://github.com/herdrdev/herdr/commit/0f8ad128b65869d683253753a477c0ccafca9bf2) fix: read Windows clipboard images in WSL (#3572)
- [`0496636d`](https://github.com/herdrdev/herdr/commit/0496636dc75db14a99aa71a7cadb006dc027d5c6) fix(windows): preserve ctrl+slash key identity (#3578)
- [`27b05c10`](https://github.com/herdrdev/herdr/commit/27b05c1082790e33e072e94822522eaea1753903) fix(client): batch host palette updates (#3580)
- [`ec745235`](https://github.com/herdrdev/herdr/commit/ec745235a95df0004e14069b79689814104c199c) fix(windows): preserve LF paste order (#3582)
- [`b07ba9ce`](https://github.com/herdrdev/herdr/commit/b07ba9ced8b57099f038bc633ed1c9a5f5b3a1ed) fix: reject Android in Unix installer (#3577)
- [`73825652`](https://github.com/herdrdev/herdr/commit/73825652244edaf11d3fddc89b5b00266edcae0d) fix: statically link the Windows CRT (#3594)
- [`3150bd92`](https://github.com/herdrdev/herdr/commit/3150bd92d6162ba248bc28fd4d40bd0d6238e1af) fix(integration): resolve Devin config on Windows (#3595)
- [`6045fe6a`](https://github.com/herdrdev/herdr/commit/6045fe6a8735609507ec8600fa07205227546e8b) fix: persist Codex resume sessions at launch (#3617)
- [`a2b12897`](https://github.com/herdrdev/herdr/commit/a2b128978a154c02311b90da778ca115758f75d7) feat: enable kitty graphics by default
- [`8162e265`](https://github.com/herdrdev/herdr/commit/8162e26509f7b91eb8dcfd47387d43af3f348bbb) fix(windows): use active release directory on PATH (#3618)
- [`987651a7`](https://github.com/herdrdev/herdr/commit/987651a760cdfe4cd9493388e8c16b8f99643a05) fix: detect codex startup update prompts (#3636)
- [`7916be16`](https://github.com/herdrdev/herdr/commit/7916be1656d8ee9c5882b52753cd47f5e58e3e7e) fix: make Windows Codex prompt delay size-aware (#3552)
- [`3a822e81`](https://github.com/herdrdev/herdr/commit/3a822e8106b45745f9d463d9167033f977353d9f) fix: preserve pixel mouse after sgr reassertion (#3637)
- [`af7e189b`](https://github.com/herdrdev/herdr/commit/af7e189bd6749e7ecfa67d8c24f79c1bb1a498b0) fix: retain mouse selections across unrelated terminal output (#3641)
- [`6c52aad5`](https://github.com/herdrdev/herdr/commit/6c52aad511b0fb601e6223bd6ad944f48cbdba6d) fix(ui): keep selections visible without host colors (#2710)
- [`50ce4ec2`](https://github.com/herdrdev/herdr/commit/50ce4ec2ddb8ec621a77d8773aa6df6d9e7441ff) fix: run the full applicable test suite on windows (#3660)
- [`6f57f2f6`](https://github.com/herdrdev/herdr/commit/6f57f2f62c5d2591647262caf15bc3c962b9c9f8) fix: resolve Windows plugin pane launch paths (#3666)
- [`ec05328a`](https://github.com/herdrdev/herdr/commit/ec05328a4413e38ebdcb84365938345e9cf47431) fix: prevent OpenCode child prompts from leaving status blocked (#3669)
- [`35b0dff9`](https://github.com/herdrdev/herdr/commit/35b0dff96579f099e0436290085024424ffb289c) chore: approve markjaquith as contributor
- [`9e9bc8a1`](https://github.com/herdrdev/herdr/commit/9e9bc8a144667a6b7debfd4f0c7a31ff0e11493a) feat: manage multiple ssh machines from one client (#3670)
- [`e366a05f`](https://github.com/herdrdev/herdr/commit/e366a05f03b6e37549c7a1744c3551553017c541) docs: publish preview documentation
- [`5a64e8da`](https://github.com/herdrdev/herdr/commit/5a64e8da4551990367dd26d77cf3b654dfa27a73) fix: consume failed selection copies without interrupting agents (#3681)
- [`9d111db9`](https://github.com/herdrdev/herdr/commit/9d111db9c83823eb4ce8623d9707e28153b01334) fix: keep manual selections active during terminal output (#3684)
- [`2329bc18`](https://github.com/herdrdev/herdr/commit/2329bc181d1d21a365704f261e11ce0ee86524a5) fix: resolve queued submissions when pty actor exits
- [`c7b79294`](https://github.com/herdrdev/herdr/commit/c7b79294e28fe7c835691a25597fabf226ecfc20) feat: add conditional styles for sidebar tokens (#3693)
- [`4b5e9bda`](https://github.com/herdrdev/herdr/commit/4b5e9bda239a0b6903889062d756424578e94691) fix: match claude bash permission prompts at every cursor position (#3615)
- [`48281813`](https://github.com/herdrdev/herdr/commit/482818130407691154d1635d4029b95d0e730104) feat: make ui.pane_borders a three-state auto/always/off mode (#3234)
- [`e7d82207`](https://github.com/herdrdev/herdr/commit/e7d8220788b4fa7c266a1e4457591b694478771c) fix: preserve sessions after interrupted pane exits (#3418)
- [`702aa1e4`](https://github.com/herdrdev/herdr/commit/702aa1e45527509bec73dad9b8d443f449c0379b) fix: require explicit consent for remote server replacement
- [`9be481fe`](https://github.com/herdrdev/herdr/commit/9be481fea6f884555dffdc39ff88286a4b07db46) docs: prepare 0.9.0 release documentation
- [`b99002ac`](https://github.com/herdrdev/herdr/commit/b99002ac99b09e00b4ca692436cb15a6b0d676f1) release: v0.9.0

#### Herdr post-release commits (not additional skill changes)

- [`a9f3ad5f`](https://github.com/herdrdev/herdr/commit/a9f3ad5fd4fdbb9bf6b422532f516114ce23ed10) docs: publish release distribution for v0.9.0
- [`62431dbd`](https://github.com/herdrdev/herdr/commit/62431dbd033bf1be2fe87fbc526df28084214e49) fix: reduce idle ssh cpu without dropping final output (#3728)
- [`792b2baa`](https://github.com/herdrdev/herdr/commit/792b2baa447a3ed413cc755ea3d76582021c648a) docs: publish preview documentation
- [`9e01168b`](https://github.com/herdrdev/herdr/commit/9e01168b140ce8e3821131345dc82bc2bf9994eb) fix: show ssh errors during machine setup (#3733)
- [`ffa0892e`](https://github.com/herdrdev/herdr/commit/ffa0892ef87d927eef78fe8068de4d90201fb20b) chore: move marketplace worker to website repository
- [`68c7b78e`](https://github.com/herdrdev/herdr/commit/68c7b78ec237034cbb0e21c8666842ed7991641d) fix: collapse worktree groups with saved machines (#3781)
- [`8996fc54`](https://github.com/herdrdev/herdr/commit/8996fc54fe4596368a1677821b1a390a70c56ab0) fix: support preinstalled windows remote hosts (#3661)
- [`8be4cf76`](https://github.com/herdrdev/herdr/commit/8be4cf765afddfd9cf3206602ba4dab682a29fa1) fix: restore autofocus when creating worktrees (#3787)
- [`b9ce9686`](https://github.com/herdrdev/herdr/commit/b9ce96869e89937278d673d70ae4c135dd318469) feat: navigate and highlight workspaces across machines (#3755)
- [`1f773dd6`](https://github.com/herdrdev/herdr/commit/1f773dd6f44ab5a66371d4249c3d6f33a02d1069) fix: avoid full-screen copies for retained client updates (#3837)
- [`1682cab3`](https://github.com/herdrdev/herdr/commit/1682cab3263b27b296f477552a4e79ab54923091) fix: restore plugin focus events for client navigation (#3850)
- [`1f1b20cb`](https://github.com/herdrdev/herdr/commit/1f1b20cb5d2a62437e1b21e237164478f9582f52) fix: retain double-click selections and make tests root-safe (#3854)
- [`985d3442`](https://github.com/herdrdev/herdr/commit/985d3442b4b8a6f2e25a62821aab58d63d8ce2cf) fix: project public agent focus to attached clients (#3764)
- [`120c6820`](https://github.com/herdrdev/herdr/commit/120c682008a85dc17d7a13cc619a2fd5d25f3924) fix: restore connected session navigator tree glyphs (#3861)
- [`6fe8f818`](https://github.com/herdrdev/herdr/commit/6fe8f818b91a2565f3546f9dc6b3b18f8a55b065) fix(pi): support Windows session paths (#3729)
- [`0911056d`](https://github.com/herdrdev/herdr/commit/0911056d7eb8fe40bd66acab7e0b7cc71acd4f6a) fix: stop token selection at CJK punctuation (#3708)
- [`e1bb3df0`](https://github.com/herdrdev/herdr/commit/e1bb3df0ac4dd80d7a324deb53cd91d13b942800) fix: keep spaces sidebar stable during resize (#3862)
- [`6a93b756`](https://github.com/herdrdev/herdr/commit/6a93b756e9397f98884e946b84bb4ce5a5f5636e) fix: accept session names after option terminator (#3222)
- [`a5206031`](https://github.com/herdrdev/herdr/commit/a52060315e1c2b694ffa147f869cd856306c46e0) fix(linux): identify Herdr desktop notifications (#3639)
- [`7265a2b1`](https://github.com/herdrdev/herdr/commit/7265a2b101c9541a4ee5c800485b074774be26a7) fix(windows): preserve legacy mouse reports over ssh (#3742)
- [`3813af0f`](https://github.com/herdrdev/herdr/commit/3813af0ffee325bf6bf6ee78ee952240524d0ee1) fix: use host background for pane selection highlights (#3894)
- [`406c9e4f`](https://github.com/herdrdev/herdr/commit/406c9e4feeacdb80dfbaf33145acd7ccc93695d5) fix: preserve focused viewer geometry during activation (#3746)
- [`241a1e0f`](https://github.com/herdrdev/herdr/commit/241a1e0fad651f441d97b8373f14ef193b3d9faf) fix(input): accept WezTerm control key reports (#3592)
- [`bf76cef8`](https://github.com/herdrdev/herdr/commit/bf76cef889257a56b29f892816cff827b34c23da) fix: accept machine add options before the SSH target (#3897)
- [`90e947a6`](https://github.com/herdrdev/herdr/commit/90e947a6e26e02f10ec7f1694c4eb5b78a86406b) fix: bound mouse selection repaint cadence (#3901)

### cursor/plugins

[Immutable compare](https://github.com/cursor/plugins/compare/efa2a531985e0a8084d36ff3cf87233be8a9f34b...7366ac128bdf95f45e6734f412b49a4031800169). Ancestry verified. 15 commits.

Changed carried paths:

```text
M	pstack/skills/unslop/SKILL.md
```

- [`7314f723`](https://github.com/cursor/plugins/commit/7314f723a487ec406b6369fe5865ba034cfed166) fix(pstack): shrink logo under 512KiB (#309)
- [`659a6363`](https://github.com/cursor/plugins/commit/659a6363c09babba0602edd0dff7d308ed2f3b18) feat(advisor): add Advisor plugin (Grok 4.6 consults at key checkpoints) (#314)
- [`93b00b89`](https://github.com/cursor/plugins/commit/93b00b89ef425a9c1bac0d0b317dfc49c930ac99) fix(advisor): address hook scripts via CURSOR_PLUGIN_ROOT (#315)
- [`e8d856f0`](https://github.com/cursor/plugins/commit/e8d856f0273b42ebafe0ec3546bd645709e7c1b0) pstack: density and mannered-prose pass across the skills, two new principle leaves (#329)
- [`d7cde2b8`](https://github.com/cursor/plugins/commit/d7cde2b84eadbcd6fd890302c876f4436ccb6d82) pstack: replace semicolons, em dashes, and connector colons in skill prose with periods or commas (#331)
- [`71ed0d10`](https://github.com/cursor/plugins/commit/71ed0d1076fec562c1b74ee353121a8d00f75382) chore(pstack): bump to 0.15.0 and sync README/docs counts (#333)
- [`2b8ae2ee`](https://github.com/cursor/plugins/commit/2b8ae2ee306f823d54879d3da7f8496b73c31d5d) feat(grok-voice): add Grok Voice plugin (add-voice, add-dictation, add-read-aloud, debug-voice) (#337)
- [`224cf324`](https://github.com/cursor/plugins/commit/224cf32403e87457ac16b4f77f835f59d5f00a9f) feat(attio): add Attio third-party MCP plugin
- [`27e2a62f`](https://github.com/cursor/plugins/commit/27e2a62ff94f9af4b5e68435e41cdceacadb840c) Merge pull request #339 from cursor/cursor/attio-mcp-plugin-6e76
- [`52964395`](https://github.com/cursor/plugins/commit/52964395e441917d9363ec0e5464c3fc9bf06a2d) Add Hunter third-party MCP plugin with API key header auth
- [`df3fb154`](https://github.com/cursor/plugins/commit/df3fb154fb982fb83f649de8646d4af6a0cb16b3) Merge pull request #340 from cursor/cursor/hunter-mcp-plugin-86e6
- [`f8abeddd`](https://github.com/cursor/plugins/commit/f8abeddd1862dc73704e3d719dd73df0d51b8c71) pstack: every claim carries its evidence or its label (#341)
- [`9bd4a828`](https://github.com/cursor/plugins/commit/9bd4a8289f1c3fe870d518051772762a78b66ea0) grok-voice: add logo (#342)
- [`0c43e29e`](https://github.com/cursor/plugins/commit/0c43e29ee8e8c79207e5303d2a41ba1c701cf2cf) feat(third_party): add Gamma plugin
- [`7366ac12`](https://github.com/cursor/plugins/commit/7366ac128bdf95f45e6734f412b49a4031800169) Merge pull request #347 from cursor/minu/plugin-gamma

### apollographql/skills

[Immutable compare](https://github.com/apollographql/skills/compare/c288eb80629dd2309eed81f23d693f66a452d043...c288eb80629dd2309eed81f23d693f66a452d043). Ancestry verified. 0 commits.

Changed carried paths:

```text
(none)
```

