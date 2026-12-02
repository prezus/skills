---
name: worktrees
description: Create, list, remove or convert git worktrees in the one-folder-per-repo layout (bare repo in .bare/, each branch checked out as a sibling folder). Use when starting parallel work on another branch, setting up a repository for worktrees, cleaning up a finished worktree, or when a repo folder contains .bare/.
---

# Git worktrees

Every repository is one folder. The repository itself is in `.bare/`; each branch you
work on is a sibling folder named after the branch (`/` becomes `-`):

```text
<repo>/
  .git        # a file: "gitdir: ./.bare"
  .bare/      # the repository: objects, refs, config, hooks, stashes
  main/       # worktree for main
  fix-login/  # worktree for fix/login
```

Never put a worktree in `/tmp` or inside another checkout. Run builds, tests and
editors from a branch folder, not from `<repo>/`.

All operations go through `git wt` (`~/.local/bin/git-wt`, from the dotfiles repo).
`git wt help` lists them (`git wt --help` asks git for a man page that does not exist).

## Recognise the layout

`git wt root` prints `<repo>` from anywhere inside it, and fails with
"not a .bare layout" in an ordinary clone. In an ordinary clone, use plain
`git worktree` or ask before converting it.

## Start work on a branch

```bash
cd "$(git wt add <branch> [base])"
```

`git wt add` fetches, then reuses a local branch, tracks `origin/<branch>`, or creates
the branch from `[base]` (default: origin's default branch). It prints the new folder.
Install dependencies in the new folder: `node_modules`, `.env` and build output are
per worktree.

## Review someone else's branch

```bash
cd "$(git wt review <branch> [dir])"
```

Checks out `origin/<branch>` detached, so no local branch is created. Remove it with
`git wt remove <dir>` when done.

## Finish a branch

1. Check nothing is left: `git -C <repo>/<dir> status --short --branch`. Commit, push or
   ask; never discard someone's changes.
2. `git wt remove <dir>`. It refuses while the folder has modified or untracked files;
   do not add `--force`.
3. Add `--branch` to also delete the branch. It is deleted only if merged; an unmerged
   branch is kept and reported.

## New clone

```bash
git wt clone <url> [dir]
```

## Convert an existing clone

`git wt convert <path>` turns `<path>/` into `<path>/.bare` + `<path>/<branch>/` in place.
It keeps unstaged, untracked and ignored files, stashes, hooks, config and reflogs, and
repairs other linked worktrees. It refuses with staged changes, a detached HEAD, an
in-progress merge or rebase, or submodules.

Converting moves the checked-out files one folder down, so anything that refers to the
old path breaks: stow symlinks, `$DOTFILES_DIR`, editor projects, launchd jobs, scripts.
**Ask before converting**, and never convert `~/Projects/dotfiles` or
`~/Projects/skills`: every stowed link and skill symlink points into them.

## Repair

- Moved `<repo>/`: links are relative (`worktree.useRelativePaths`), so nothing to do.
- `git worktree list` shows `prunable`: check with `git worktree prune --dry-run -v`,
  then prune only entries whose folders are really gone.
- A worktree reports a broken `.git` file: `git -C <repo> worktree repair <path>`.
- `git wt add` finds no `origin/<branch>` that exists on the remote: the root was set up
  by hand. `git -C <repo> config --get remote.origin.fetch` must print
  `+refs/heads/*:refs/remotes/origin/*`; set it, then `git -C <repo> fetch --prune origin`.
