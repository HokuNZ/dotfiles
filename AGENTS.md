# AGENTS.md

Project context for AI coding agents (Claude Code, Codex, Cursor and other tools that read `AGENTS.md`). The repo-root `CLAUDE.md` imports this file.

## This fork

`HokuNZ/dotfiles` sets up Hoku team Macs. It is a fork of `rowan/dotfiles` (remote `upstream`) that installs a deliberately minimal subset of upstream and leaves out its developer tooling.

**Before syncing from upstream, read `UPSTREAM.md`.** It lists every deliberate divergence and the merge procedure. GitHub's "Sync fork" button can't be used: the fork carries its own commits, so it can only fast-forward or discard them.

This file is the fork's own. On an upstream merge, keep this version and port across only what is true of this repo.

## Key commands

```bash
# New machine: install Xcode Command Line Tools, then
git clone https://github.com/HokuNZ/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
source scripts/install.zsh

# Update an existing machine
dot              # Homebrew bundle, macOS defaults, app install scripts, macOS updates
dot --upgrade    # also upgrade all Homebrew packages
dot --edit       # open the repo in $EDITOR

# One-time cleanup for known issues
source scripts/cleanup.zsh
```

`dot` runs `scripts/update.zsh` under `set -e`, sourcing `homebrew.zsh`, `defaults.zsh` and `apps.zsh` (which sources every `apps/*/install.zsh`). An unguarded failing command in any of them aborts the whole run.

## Layout

- `apps/<tool>/` - per-tool configuration. Each may contain:
  - `*.symlink` - linked into `$HOME` by `scripts/terminal.zsh`
  - `path.zsh` - PATH setup, sourced first by `~/.zshrc`
  - `*.zsh` - configuration, sourced second
  - `completion.zsh` - completions, sourced last
  - `install.zsh` - run by `dot`
- `apps/homebrew/Brewfile` - packages, casks and Mac App Store apps. Unwanted upstream entries are **commented out, not deleted**, to keep merges small
- `scripts/` - `install.zsh` (new machine), `update.zsh` (called by `dot`), `homebrew.zsh`, `defaults.zsh` (Dock apps only; no system defaults), `apps.zsh`, `terminal.zsh`, `cleanup.zsh`
- `bin/` - commands on PATH, including `dot`
- `functions/` - shell functions

Environment: `$DOTFILES` is `~/.dotfiles`; `$PROJECTS` is `~/Documents/Code`.

## Claude Code defaults (`apps/claude/`)

`install.zsh` copies team defaults into `~/.claude/` and never overwrites them, so each person can personalise their config:

- `CLAUDE.md` - team default instructions, copied only if `~/.claude/CLAUDE.md` is missing
- `skills/`, `commands/` - each entry is copied if no entry of that name exists. New defaults reach everyone on their next `dot`; changes to an existing default don't, and a default someone deleted comes back

No `settings.json`, hooks, plugins or sub-agents are installed.

To add a skill, create `apps/claude/skills/<name>/SKILL.md`; the directory name must match the frontmatter `name`. For a third-party skill, copy it in, rewrite the `description` in your own words, and record source URL, commit and licence in an HTML comment under the frontmatter. Keep team defaults general purpose: not everyone on the team is a developer.

## Rules for changes

- Scripts must cope with tools that aren't installed. Guard with `command -v` or `[[ -d /Applications/App.app ]]` and fail gracefully; shell startup files run on every login
- Nothing personal in team defaults: no individual names, home paths, licences or private project lists
- Record lessons in `LEARNINGS.md` when merging PRs
