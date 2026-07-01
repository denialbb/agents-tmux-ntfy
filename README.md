# Unified Agent Notification Setup

A unified notification system that integrates multiple AI coding agents with `tmux-agent-indicator` and `ntfy.sh` push notifications. 

Whenever any of your CLI agents require user permission or input, your tmux visual status updates, and a push notification is dispatched containing context on the agent name, workspace directory, and the exact tool/command requesting authorization.

## Supported Agents
1. **Claude Code** (via `~/.claude/settings.json` hooks)
2. **OpenCode** (via `~/.config/opencode/plugins/` JavaScript plugin)
3. **Pi Agent** (via `~/.pi/agent/extensions/` TypeScript extension)
4. **Antigravity CLI (agy)** (via global `~/.gemini/config/hooks.json`)

## Features
- **Visual Tmux Feedback**: Auto-updates window titles, pane borders, and status icons based on whether agents are `running`, `done`, or `needs-input`.
- **Command & Tool Context**: Notifications contain the specific tool and command requested (e.g. `run_command: python3 verify.py`).
- **Debounced Push Alerts**: A 2-second debounce verification prevents sending `ntfy.sh` alerts for auto-approved actions that execute instantly.
- **Removed Window Noise**: Context logs focus strictly on the active tmux session and CWD path.

## Quick Installation

1. Clone or copy this repository directory to your local machine.
2. Run the automated installer:
   ```bash
   ./install.sh
   ```
3. Update your `ntfy.sh` topic in `~/.config/agent-notify.conf` (defaults to `agents-00BB`):
   ```bash
   NTFY_TOPIC="your-custom-topic"
   ```
4. Add the following to your `~/.config/tmux/tmux.conf` if not already present, then reload tmux (`tmux source-file ~/.config/tmux/tmux.conf`):
   ```tmux
   # Enable notifications on state changes
   set -g @agent-indicator-notification-enabled 'on'
   set -g @agent-indicator-notification-states 'needs-input,done'

   # Visual settings (example)
   set -g @agent-indicator-style 'fg=red,bg=black'
   set -g @agent-indicator-animation 'on'
   set -g @agent-indicator-animation-enabled 'on'
   ```
