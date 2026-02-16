#!/usr/bin/env bash
set -euo pipefail

REMINDERS_FILE="$HOME/.claude/reminders.json"

# Graceful exit if no file or no jq
[ -f "$REMINDERS_FILE" ] || exit 0
command -v jq &>/dev/null || exit 0

TODAY=$(date "+%Y-%m-%d")
PROJECT_DIR="$(pwd)"

# Find due reminders for this project (prefix match so subdirs see parent reminders)
DUE_REMINDERS=$(jq --arg today "$TODAY" --arg project "$PROJECT_DIR" '
  [.reminders // [] | .[] |
    select(
      .status == "pending" and
      .due_at <= $today and
      (.project as $proj | $project | startswith($proj))
    )
  ] | if length == 0 then null else . end
' "$REMINDERS_FILE" 2>/dev/null) || exit 0

[ "$DUE_REMINDERS" = "null" ] && exit 0
[ -z "$DUE_REMINDERS" ] && exit 0

COUNT=$(echo "$DUE_REMINDERS" | jq 'length')
[ "$COUNT" -eq 0 ] && exit 0

# Build context message using jq for proper JSON escaping
CONTEXT_MSG=$(echo "$DUE_REMINDERS" | jq -r '
  "You have \(length) reminder(s) due for this project. Proactively mention these to the user at the start of the session:\n\n" +
  ([.[] |
    "- [\(.id)] \(.summary) (due \(.due_at))" +
    (if .context != "" then "\n  Context: \(.context)" else "" end)
  ] | join("\n")) +
  "\n\nUse /remind done <id> to mark reminders as complete."
')

# Output as hookSpecificOutput so Claude sees the reminders
jq -n --arg ctx "$CONTEXT_MSG" '{"hookSpecificOutput": {"additionalContext": $ctx}}'
