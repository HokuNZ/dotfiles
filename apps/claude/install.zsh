# Set up Claude Code user config in ~/.claude/
# These files are personal to each user - we copy defaults on first setup
# but never overwrite existing config. Old symlinks from a previous
# install are migrated to local copies.
#
# settings.json and hooks/ are deliberately not installed: the repo copies
# carry upstream's personal choices (skipped permission prompts, plugins,
# a Stop hook that expects project-local verify scripts).

CLAUDE_DIR="$HOME/.claude"
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
SOURCE="$DOTFILES/apps/claude/CLAUDE.md"

mkdir -p "$CLAUDE_DIR"

if [[ -L "$CLAUDE_MD" ]]; then
    # Migrate from old symlink approach: replace with a real copy
    SOURCE_TARGET="$(readlink "$CLAUDE_MD")"
    if [[ -f "$SOURCE_TARGET" ]]; then
        rm "$CLAUDE_MD"
        cp "$SOURCE_TARGET" "$CLAUDE_MD"
    else
        # Broken symlink - fall back to repo default
        rm "$CLAUDE_MD"
        cp "$SOURCE" "$CLAUDE_MD"
    fi
    echo "Migrated $CLAUDE_MD from symlink to local copy"
    echo "  You can personalise this file with your own preferences."
elif [[ -e "$CLAUDE_MD" ]]; then
    # Real file already exists - don't touch it
    :
else
    # First-time setup: copy the default
    cp "$SOURCE" "$CLAUDE_MD"
    echo "Created $CLAUDE_MD with default config"
    echo "  Personalise this file with your name and preferences."
fi

# # Install Claude Code plugins (official)
# if command -v claude &> /dev/null; then
#     for plugin in "frontend-design@claude-plugins-official" "pr-review-toolkit@claude-plugins-official"; do
#         if claude plugin install "$plugin" 2>&1; then
#             echo "Installed plugin: $plugin"
#         else
#             echo "\033[00;33mWarning: Failed to install plugin: $plugin\033[0m"
#         fi
#     done
# else
#     echo "\033[00;33mWarning: claude CLI not found, skipping plugin installation\033[0m"
# fi

# copy_default_dir NAME
# Copies each entry of apps/claude/NAME into ~/.claude/NAME unless an entry
# with that name already exists, so users keep their own edits and still pick
# up new defaults. A deleted default comes back on the next run. A symlink from
# an earlier install is replaced with a real copy.
copy_default_dir() {
    local name="$1"
    local target="$CLAUDE_DIR/$name"
    local src="$DOTFILES/apps/claude/$name"
    local entry

    if [[ ! -d "$src" ]]; then
        echo "\033[00;33mWarning: Source directory not found: $src\033[0m"
        return 0
    fi

    if [[ -L "$target" ]]; then
        rm "$target"
        echo "Migrated $target from symlink to local copy"
    fi
    mkdir -p "$target"

    for entry in "$src"/*(N); do
        if [[ ! -e "$target/${entry:t}" ]]; then
            cp -R "$entry" "$target/" && echo "Added default $name/${entry:t}"
        fi
    done
}

copy_default_dir skills
copy_default_dir commands
copy_default_dir agents
