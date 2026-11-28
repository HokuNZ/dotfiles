# Syncing with upstream

`HokuNZ/dotfiles` is the Hoku team fork of `rowan/dotfiles`. The fork carries its own commits, so GitHub's "Sync fork" button can't be used: it only fast-forwards or discards fork commits. Sync with a merge on a branch, reviewed as a PR.

## Deliberate divergences

Keep these on every merge. Upstream changes to these files need a decision, not a blind "take theirs".

| Area | Fork | Upstream |
|---|---|---|
| `apps/homebrew/Brewfile` | Minimal team set. Unwanted entries are **commented out, not deleted**, to keep diffs small | Full personal set |
| `apps/claude/install.zsh` | Copies `CLAUDE.md` if missing, and each missing entry of `skills/` and `commands/`; never overwrites. No settings, hooks, plugins or agents | Symlinks everything, jq-merges `settings.json`, installs plugins |
| Developer tooling in `apps/claude/` | Deleted: `agents/`, `hooks/`, `settings.json`, `commands/copilot-review.md`, `commands/second-opinion.md`. When upstream edits one, the merge shows a modify/delete conflict: resolve with `git rm` | Present |
| `apps/claude/CLAUDE.md` | Team default. Port generic rules from upstream; strip anything personal (names, Dropbox paths, licences, stacks) | Rowan's personal global instructions |
| `scripts/defaults.zsh` | No system defaults; only adds a few Dock apps via `add_dock_app` | ~20 `defaults write` calls, Safari, Calendar, full Dock reset |
| `apps/postico/` | Deleted (contains production connection favourites) | Present |
| `LEARNINGS.md` | Fork's own, trimmed to lessons that apply here. Keep ours on conflict | Includes lessons about upstream's developer tooling |
| `AGENTS.md` | Fork's own team version. Keep ours on conflict; port only what is true of this repo | Upstream's developer-oriented version |
| `apps/ruby/install.zsh` | Same, but a failed `gem install` warns instead of aborting `dot` | `gem install` unguarded under `set -e` |
| `apps/tmux/` | Accepted as-is: install appends any missing `default-projects` line on every `dot`, so pruned defaults return. Prune personal projects from `default-projects` here | Same |
| `apps/tmux/default-projects` | Personal projects removed (e.g. `SwiftIMAP`) | Rowan's project list |
| `UPSTREAM.md` (this file) | Fork only | n/a |

## Procedure

```bash
git fetch upstream
git rev-list --left-right --count upstream/main...main   # behind / ahead

# Preview conflicts without touching the working tree
git merge-tree --write-tree --name-only main upstream/main

git checkout -b sync-upstream-YYYY-MM
git merge upstream/main --no-ff --no-commit
```

Then:

1. Resolve conflicts using the divergences table above.
2. **Review the files that merged without conflicts too.** Upstream lines can silently re-enable packages or behaviour the fork removed (e.g. an enabled Brewfile cask next to an unchanged commented line). `git diff --cached main --stat`, then read each diff.
3. Check new upstream scripts for tools the fork doesn't install (see `LEARNINGS.md`: "Watch for missing dependencies").
4. Update this table and `AGENTS.md` if a new divergence appears.
5. `zsh -n` every changed `*.zsh`, commit the merge, open a PR into `main`.

Fixes made in the fork that upstream would also want go upstream as a separate PR, not as a fork-only commit; otherwise the same change lands twice under different SHAs and conflicts on the next sync.
