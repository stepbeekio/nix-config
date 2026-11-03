# Version control: use Jujutsu (jj), not git

I use [Jujutsu](https://docs.jj-vcs.dev/latest/) (`jj`) as my VCS. Prefer `jj`
commands over `git` for everything: inspecting history, describing and
creating changes, bookmarks, rebasing, pushing.

## Before doing any VCS work in a repo

Check whether the repo is set up for jj: run `jj root`, or look for a `.jj/`
directory at the repo root.

- **jj is set up:** use `jj`. Only fall back to `git` for things jj can't do,
  and say so when you do.
- **jj is not set up** (a plain git repo): **stop and tell me** before making
  any VCS changes. Don't run `jj git init` yourself, and don't silently carry
  on with git. I'll decide whether to colocate jj (`jj git init --colocate`)
  or to use git for that repo. Read-only inspection with git (status, log,
  diff) is fine while you wait.

## Working with jj

- The working copy is a change (`@`), and edits are snapshotted
  automatically, so there's no staging area and no `git add`.
- Describe the current change with `jj describe -m "..."`, then start the next
  one with `jj new`. `jj commit -m "..."` does both in one step.
- jj opens an editor for some commands. Always pass `-m` (or otherwise avoid
  an interactive editor), and never use interactive flags like `-i` or
  `--interactive`: they hang in a non-interactive shell.
- Commands that show output can open a pager, so pass `--no-pager` (or set
  `--color=never` when parsing output).
- Bookmarks don't move on their own. Move them with
  `jj bookmark move <name> --to <rev>`, or with my alias `jj tug`, which
  advances the nearest bookmark to `@-`.
- Push with `jj git push` (`--bookmark <name>`, or `--change <rev>` to create
  one). Only push when I ask.
- If something goes wrong, `jj op log` and `jj undo` can undo it. Mention it
  if you use them.
- `jj diff --git` gives a plain patch; my default diff output is difftastic.
