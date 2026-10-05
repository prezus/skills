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
  LICENSE-herdr              # upstream Apache-2.0 license, preserved for attribution
  LICENSE-cursor-plugins-pstack # upstream MIT license, preserved for attribution
  LICENSE-apollographql-skills  # upstream MIT license, preserved for attribution
  LICENSE-samber-cc-skills-golang # upstream MIT license, preserved for attribution
  LICENSE-elithrar-dotfiles   # upstream MIT license, preserved for attribution
vendor-manifest.json        # provenance: upstream source, pinned commit, per-skill mapping
VENDORING.md                # how to sync / update vendored skills — READ BEFORE re-syncing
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

- [mattpocock/skills](https://github.com/mattpocock/skills) (MIT): 24 skills from Matt's
  Claude Code plugin (`engineering` + `productivity`). `grilling` was adopted and is now
  maintained locally.

**Engineering:** `ask-matt` · `code-review` · `codebase-design` · `diagnosing-bugs` ·
`domain-modeling` · `grill-with-docs` · `implement` · `improve-codebase-architecture` ·
`prototype` · `research` · `resolving-merge-conflicts` · `setup-matt-pocock-skills` ·
`tdd` · `to-spec` · `to-tickets` · `triage` · `wayfinder` · `wizard`

**Productivity:** `grill-me` · `handoff` · `teach` · `to-questionnaire` · `wait-what` ·
`writing-for-agents`

- [dmmulroy/anti-slop](https://github.com/dmmulroy/anti-slop) (MIT):
  `install-anti-slop`, including its bundled Oxlint plugin and installer.

- [dmmulroy/skills](https://github.com/dmmulroy/skills) (MIT): `bro` and
  `coding-standards`.

- [herdrdev/herdr](https://github.com/herdrdev/herdr) (Apache-2.0): `herdr`, the
  release-matched instructions for controlling Herdr panes, tabs, workspaces, commands,
  and agents.

- [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack) (MIT): `unslop`
  from the pstack plugin.

- [samber/cc-skills-golang](https://github.com/samber/cc-skills-golang) (MIT): all 46
  `golang-*` skills, including their references, examples, templates, and evals. Start
  with `/golang-how-to` for routing across Go language, architecture, testing,
  performance, security, tooling, and library-specific guidance. The complete skill
  list is recorded in `vendor-manifest.json`.

- [elithrar/dotfiles](https://github.com/elithrar/dotfiles) (MIT):
  `wow-addon-development`, including its client, packaging, UI, persistence,
  performance, layout, and validation references and Codex metadata.

## Adapted skills

- [apollographql/skills](https://github.com/apollographql/skills) (MIT):
  `rust-best-practices`, pinned from commit `c288eb8`. It is maintained locally so its
  manual-only invocation policy survives upstream syncs. Run it as `/rust-best-practices`.

> **Do not hand-edit vendored skills.** They are re-synced from upstream. To change one,
> either adopt it (move it out of the vendored set and record that in `vendor-manifest.json`)
> or contribute the change upstream. See [VENDORING.md](./VENDORING.md).

Some of these (`triage`, `to-tickets`, `code-review`, `implement`) expect you to have run
`/setup-matt-pocock-skills` first, which writes an issue-tracker + labels config into
`docs/agents/` of the *target* project.

## Credits

Vendored skills retain their upstream licenses — see `skills/LICENSE-mattpocock`,
`skills/LICENSE-dmmulroy-anti-slop`, `skills/LICENSE-dmmulroy-skills`, `skills/LICENSE-herdr`,
`skills/LICENSE-cursor-plugins-pstack`, `skills/LICENSE-apollographql-skills`, and
`skills/LICENSE-samber-cc-skills-golang`, and `skills/LICENSE-elithrar-dotfiles`. Thanks to
Matt Pocock for the
[skills](https://github.com/mattpocock/skills) collection, Dillon Mulroy for
[anti-slop](https://github.com/dmmulroy/anti-slop) and the selected skills from
[dmmulroy/skills](https://github.com/dmmulroy/skills), the Herdr contributors for
[Herdr](https://github.com/herdrdev/herdr), Lauren Tan for pstack's
[unslop](https://github.com/cursor/plugins/tree/main/pstack/skills/unslop) skill, and Apollo GraphQL for
[rust-best-practices](https://github.com/apollographql/skills/tree/main/skills/rust-best-practices),
Samuel Berthe for [cc-skills-golang](https://github.com/samber/cc-skills-golang),
and Matt Silverlock for
[wow-addon-development](https://github.com/elithrar/dotfiles/tree/main/.agents/skills/wow-addon-development).
The vendoring workflow was also inspired by `dmmulroy/skills`.
