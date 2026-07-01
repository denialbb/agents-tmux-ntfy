#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Agent Notification Setup..."

# 1. Install agent-notify.sh to ~/.local/bin
mkdir -p "$HOME/.local/bin"
cp "$SCRIPT_DIR/agent-notify.sh" "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/agent-notify.sh"
echo "✓ Installed agent-notify.sh to ~/.local/bin/"

# 2. Install config to ~/.config
mkdir -p "$HOME/.config"
if [ ! -f "$HOME/.config/agent-notify.conf" ]; then
    cp "$SCRIPT_DIR/agent-notify.conf" "$HOME/.config/"
    echo "✓ Installed agent-notify.conf to ~/.config/"
else
    echo "  ~/.config/agent-notify.conf already exists, skipping."
fi

# 3. Install Claude Code hooks
CLAUDE_DIR="$HOME/.claude"
mkdir -p "$CLAUDE_DIR"
CLAUDE_SETTINGS="$CLAUDE_DIR/settings.json"
if [ -f "$CLAUDE_SETTINGS" ]; then
    # Use python to merge hooks cleanly
    python3 - "$CLAUDE_SETTINGS" <<'PY'
import sys, json
path = sys.argv[1]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
except Exception:
    data = {}
hooks = data.setdefault("hooks", {})
hooks["UserPromptSubmit"] = [
    {"matcher": "", "hooks": [{"type": "command", "command": "/home/denial/.local/bin/agent-notify.sh claude off"}]},
    {"matcher": "", "hooks": [{"type": "command", "command": "/home/denial/.local/bin/agent-notify.sh claude running"}]}
]
hooks["PermissionRequest"] = [
    {"matcher": "", "hooks": [{"type": "command", "command": "/home/denial/.local/bin/agent-notify.sh claude needs-input"}]}
]
hooks["Stop"] = [
    {"matcher": "", "hooks": [{"type": "command", "command": "/home/denial/.local/bin/agent-notify.sh claude done"}]}
]
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PY
    echo "✓ Integrated Claude Code hooks in ~/.claude/settings.json"
else
    cp "$SCRIPT_DIR/claude-settings.json" "$CLAUDE_SETTINGS"
    echo "✓ Created ~/.claude/settings.json with hooks"
fi

# 4. Install OpenCode Plugin
OPENCODE_PLUGINS="$HOME/.config/opencode/plugins"
mkdir -p "$OPENCODE_PLUGINS"
cp "$SCRIPT_DIR/opencode-tmux-agent-indicator.js" "$OPENCODE_PLUGINS/"
echo "✓ Installed OpenCode plugin to ~/.config/opencode/plugins/"

# 5. Install Pi Agent Extension
PI_EXTENSIONS="$HOME/.pi/agent/extensions"
mkdir -p "$PI_EXTENSIONS"
cp "$SCRIPT_DIR/tmux-agent-indicator.ts" "$PI_EXTENSIONS/"
echo "✓ Installed Pi Agent extension to ~/.pi/agent/extensions/"

# 6. Install Antigravity Hooks
AGY_CONFIG_DIR="$HOME/.gemini/config"
mkdir -p "$AGY_CONFIG_DIR"
AGY_HOOKS="$AGY_CONFIG_DIR/hooks.json"
if [ -f "$AGY_HOOKS" ]; then
    # Merge hook group using Python
    python3 - "$AGY_HOOKS" "$SCRIPT_DIR/agy-hooks.json" <<'PY'
import sys, json
path, src = sys.argv[1], sys.argv[2]
try:
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
except Exception:
    data = {}
try:
    with open(src, "r", encoding="utf-8") as f:
        src_data = json.load(f)
    data.update(src_data)
except Exception:
    pass
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PY
    echo "✓ Integrated Antigravity hooks in ~/.gemini/config/hooks.json"
else
    cp "$SCRIPT_DIR/agy-hooks.json" "$AGY_HOOKS"
    echo "✓ Created ~/.gemini/config/hooks.json with hooks"
fi

echo "Done! Please run: tmux source-file ~/.config/tmux/tmux.conf to ensure indicators are active."
