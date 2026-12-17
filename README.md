# skills

Source of truth for our AI Agent Skills — the ones we author ourselves, plus skills
**vendored** from other people's repos so our whole collection is self-contained and
works across every coding agent we use.

Skills follow the [Agent Skills open standard](https://agentskills.io): each skill is a
directory containing a `SKILL.md` (YAML frontmatter + Markdown body), optionally with
`references/`, `scripts/`, and an `agents/openai.yaml` shim for Codex.

## Layout

```
skills/                     # every skill lives here, one level deep (name = slash command)
  <our-skills>/SKILL.md     # skills we author
  code-review/SKILL.md      # vendored from mattpocock/skills — do NOT hand-edit
  install-anti-slop/        # vendored from dmmulroy/anti-slop — includes scripts/assets
  tdd/SKILL.md              # vendored from mattpocock/skills — do NOT hand-edit
  ...
  LICENSE-mattpocock        # upstream MIT license, preserved for attribution
  LICENSE-dmmulroy-anti-slop # upstream MIT license, preserved for attribution
  LICENSE-dmmulroy-skills    # upstream MIT license, preserved for attribution
  LICENSE-cursor-plugins-pstack # upstream MIT license, preserved for attribution
  LICENSE-apollographql-skills  # upstream MIT license, preserved for attribution
vendor-manifest.json        # provenance: upstream source, pinned commit, per-skill mapping
VENDORING.md                # how to sync / update vendored skills — READ BEFORE re-syncing
SKILL-INDEX.md              # upstream skills we don't carry; reference only, never installed
tool-skills.lock            # hashes of tool-managed skills; checked by scripts/check-tool-skills.sh
NOTICE                      # attribution
LICENSE                     # MIT (our own work)
```

The `skills/` directory is flat on purpose: agents discover skills exactly one level deep
(`skills/<name>/SKILL.md`), and **the directory name becomes the invocation name** (`/code-review`).
Nested category folders would break discovery, so we flatten upstream's `engineering/`,
`productivity/`, … into a single level.

## How these are installed on a machine

Skills are deployed by our dotfiles ([prezus/dotfiles](https://github.com/prezus/dotfiles)),
not from this repo directly. The model is **one canonical directory, symlinked so every
agent reads it**:

```
~/.agents/skills  ->  ~/Projects/skills/skills   # read natively by Codex, Cursor, OpenCode, Pi
~/.claude/skills  ->  ~/.agents/skills           # Claude Code (only reads ~/.claude/skills)
```

See `~/Projects/dotfiles/INSTALL.md` for the exact steps. There is **no single path all
agents read**, so this two-symlink fan-out is the minimum that covers all five.

## Vendored skills

Vendored sources are pinned in `vendor-manifest.json`:

- [mattpocock/skills](https://github.com/mattpocock/skills) (MIT): 25 skills from Matt's
  Claude Code plugin (`engineering` + `productivity`). `grilling` and `research` were
  adopted and are now maintained locally. `pr` is kept manual-only through
  `frontmatterOverrides`; upstream lets the agent use it for every PR body.

**Engineering:** `ask-matt` · `code-review` · `codebase-design` · `diagnosing-bugs` ·
`domain-modeling` · `grill-with-docs` · `implement` · `implement-spec` ·
`improve-codebase-architecture` · `pr` · `prototype` · `retro` ·
`setup-matt-pocock-skills` · `tdd` · `to-spec` · `to-tickets` · `triage` ·
`wayfinder` · `wizard`

**Productivity:** `grill-me` · `handoff` · `teach` · `to-questionnaire` · `wait-what` ·
`writing-for-agents`

- [dmmulroy/anti-slop](https://github.com/dmmulroy/anti-slop) (MIT):
  `install-anti-slop`, including its bundled Oxlint plugin and installer.

- [dmmulroy/skills](https://github.com/dmmulroy/skills) (MIT): `bro` and
  `coding-standards`.

- [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack) (MIT): `unslop`
  from the pstack plugin.

## Tool-managed skills

Some tools install skills into each agent's default skill directory. Our symlinks send
those writes into `skills/`. The tool owns these files, so they are gitignored and must
not be edited or committed.

- `skills/rex/` comes from [Rex](https://www.superlogical.com/rex/docs/automate/agent-skill).
  The installer runs from `rex skill setup`, from the Mac app's **Install Rex for Agents**
  command, or from Settings → Integrations → Coding Agents. Rex writes `SKILL.md` to
  `~/.claude/skills/rex` and `~/.agents/skills/rex`, which both resolve here. Pi gets a
  second copy at `~/.pi/agent/skills/rex`, outside this repo. The file is a short stub
  (frontmatter `metadata.rex-stub`) that tells the agent to run `rex __internal skill`.
  The guide comes from the installed Rex CLI, so upgrading Rex updates it. Setup also
  installs a session-start hook in `~/.claude/settings.json` and `~/.codex/hooks.json`.
  Run `rex skill setup` on every machine, because the hook does not live in this repo.
- `skills/plannotator-*` comes from [Plannotator](https://docs.plannotator.ai/open-source/start/skills).
  The standard installer (`curl -fsSL https://plannotator.ai/install.sh | bash`) copies the
  core skills `plannotator-review`, `plannotator-annotate` and `plannotator-last` into
  `~/.claude/skills` and `~/.agents/skills`, which both resolve here. Unlike Rex, these are
  full copies, so they change only when the installer runs again. They stay user-started
  unless the installer gets `--model-invocable`. Extra skills (`plannotator-compound`,
  `plannotator-setup-goal`, `plannotator-visual-explainer`) are installed only through
  `npx skills add … --global`. Pass `--no-extras` to the installer to stop it offering them.
- `skills/synced/` holds Anthropic skills that Claude Code syncs from the claude.ai account.

The Rex setup was last verified on 2026-11-19: `rex skill status` reported every skill
and hook as `current`, and `SKILL.md` was the 579-byte `rex-stub: "2"` file. Recheck
after a Rex upgrade. These changes would be a problem:

- **The skill moves to another directory name.** It would no longer be ignored and
  would appear as untracked here. Ignore the new name and update this section.
- **The stub turns into the full guide, or gains `references/` or `scripts/`.** The
  gitignore would hide real content. Read it before trusting it.
- **Rex writes into another agent directory we symlink.** Check `rex skill status` for
  new paths.
- **`rex skill status` reports `outdated` or `foreign`.** Someone edited the file or an
  older Rex left it. Rerun `rex skill setup` and do not use `--force` blindly.

Rex has an open request for a custom install path
([Discord](https://discord.com/channels/1546797889009881158/1570878123812192276)). If that
ships, point it outside this repo and remove the ignore entry.

### Updating and checking tool-managed skills

- **Rex:** upgrading Rex updates the guide, because the stub reads it from the CLI. Run
  `rex skill setup` when `rex skill status` reports anything other than `current`.
- **Plannotator:** rerun the installer. That also updates the binary and hooks, and the
  Claude Code plugin if it is installed.

Git does not show these changes, so run `scripts/check-tool-skills.sh` after upgrading
either tool. It runs `rex skill status`, compares the tool-managed files against
`tool-skills.lock`, and lists skill folders that are neither tracked nor ignored, such as
a new Plannotator core skill or an extra installed with `--global`. Review what changed,
then run `scripts/check-tool-skills.sh --update` and commit the lock.

## Adapted skills

- [mattpocock/skills](https://github.com/mattpocock/skills) (MIT): `research`, adopted
  from commit `3cca18b`. Our version discusses findings in chat and writes repo files only
  when the user asks. Upstream's version writes a Markdown file to the repo.

- [apollographql/skills](https://github.com/apollographql/skills) (MIT):
  `rust-best-practices`, adopted from commit `c288eb8`, with `references/` refreshed from
  `7bb6475` on 2026-12-17. It is maintained locally so its
  manual-only invocation policy survives upstream syncs. Run it as `/rust-best-practices`.

> **Do not hand-edit vendored skills.** They are re-synced from upstream. To change one,
> either adopt it (move it out of the vendored set and record that in `vendor-manifest.json`)
> or contribute the change upstream. See [VENDORING.md](./VENDORING.md).

Some of these (`triage`, `to-tickets`, `code-review`, `implement`) expect you to have run
`/setup-matt-pocock-skills` first, which writes an issue-tracker + labels config into
`docs/agents/` of the *target* project.

## Credits

Vendored skills retain their upstream licenses — see `skills/LICENSE-mattpocock`,
`skills/LICENSE-dmmulroy-anti-slop`, `skills/LICENSE-dmmulroy-skills`,
`skills/LICENSE-cursor-plugins-pstack`, and `skills/LICENSE-apollographql-skills`. Thanks to
Matt Pocock for the
[skills](https://github.com/mattpocock/skills) collection, Dillon Mulroy for
[anti-slop](https://github.com/dmmulroy/anti-slop) and the selected skills from
[dmmulroy/skills](https://github.com/dmmulroy/skills), Lauren Tan for pstack's
[unslop](https://github.com/cursor/plugins/tree/main/pstack/skills/unslop) skill, and Apollo GraphQL for
[rust-best-practices](https://github.com/apollographql/skills/tree/main/skills/rust-best-practices).
The vendoring workflow was also inspired by `dmmulroy/skills`.
