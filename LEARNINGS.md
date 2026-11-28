# Learnings

Lessons from past work, updated when merging PRs. Fork-owned: on an upstream merge, keep this file and port only lessons that apply here.

## Fork management

- **Review what merged cleanly, not just the conflicts**: An upstream merge enabled `docker-desktop` and `codex` casks with no conflict, undoing the fork's choice. Read every file in `git diff --cached main --stat`, not only the conflicted ones.
- **Merge sync PRs with a merge commit**: Squash or rebase drops upstream's ancestry, so the next sync re-conflicts on everything already resolved.
- **The fork installs less than upstream assumes**: Install scripts run regardless of Brewfile state, and shell startup files run on every login. Guard with `command -v` / `[[ -d /Applications/App.app ]]` and fail gracefully.
- **Comment out Brewfile entries, don't delete them**: Keeps the diff against upstream small.
- **Send bug fixes upstream as a PR**: A fix applied separately in both repos lands under two SHAs and conflicts on the next sync.

## Shell

- **`set -e` in `scripts/update.zsh` reaches every sourced `install.zsh`**: One failing command aborts the whole `dot` run. Wrap risky commands (`|| echo "Warning: …"`), or route repeated ones through a helper that records failures for an end-of-run summary.
- **Disabling `set -e` in a sourced script must save and restore it**: `[[ -o errexit ]] && was=1 || was=; set +e; …; [[ -n $was ]] && set -e`. A bare `set -e` at the end turns errexit on in shells that never had it.
- **Timestamp backup names**: `file.bak.$(date +%Y%m%d-%H%M%S)` can't clobber an earlier backup; numbered suffixes need exists-checks.
- **`/usr/bin/trash` gives recoverable deletes**: Prefer it to `rm -rf` for anything untracked that isn't a cache.

## Claude Code defaults

- **Copy-once defaults don't propagate edits**: Changing a skill in `apps/claude/` reaches only people who don't have it yet. Ship a breaking change under a new name, or tell the team.
- **Skill frontmatter fails quietly**: An unquoted ` #` in `description` starts a YAML comment and truncates it. Quote descriptions, and check the skill list in a new session after adding one.
- **When changing a convention in a skill, grep all its files**: Rules repeat across `SKILL.md`, reference files and companion skills.

## Homebrew

- **Homebrew 6 skips untrusted third-party taps**: Either `brew trust --tap <tap>` or drop the dependency.
- **`brew bundle` is all-or-nothing**: One failed cask download aborts the run and leaves `Brewfile.lock.json` stale. The lock is gitignored, so edits to it never show in a PR.

## GitHub CLI

- **Resolve PR review threads via GraphQL**: `gh api graphql -f threadId=PRRT_… -f query='mutation($threadId: ID!) { resolveReviewThread(input: {threadId: $threadId}) { thread { isResolved } } }'`. Extra `-f` pairs become GraphQL variables, which avoids quoting trouble.
