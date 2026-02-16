#!/usr/bin/env bash
set -euo pipefail

# Usage: save-reminder.sh <due_date> <summary> [context] [source]
# due_date: +7d, +2w, +1m, or YYYY-MM-DD
# source: "auto" (default) or "manual"

if [ $# -lt 2 ]; then
  echo "Usage: save-reminder.sh <due_date> <summary> [context] [source]" >&2
  exit 1
fi

command -v jq &>/dev/null || { echo "Error: jq is required but not installed." >&2; exit 1; }

DUE_DATE_INPUT="$1"
SUMMARY="$2"
CONTEXT="${3:-}"
SOURCE="${4:-auto}"
PROJECT_DIR="$(pwd)"
REMINDERS_FILE="$HOME/.claude/reminders.json"

# Parse relative or absolute dates
parse_date() {
  local input="$1"

  # Absolute date YYYY-MM-DD
  if [[ "$input" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
    echo "$input"
    return
  fi

  # Relative date: +Nd, +Nw, +Nm
  if [[ "$input" =~ ^\+([0-9]+)([dwm])$ ]]; then
    local num="${BASH_REMATCH[1]}"
    local unit="${BASH_REMATCH[2]}"
    local days

    case "$unit" in
      d) days=$num ;;
      w) days=$((num * 7)) ;;
      m) days=$((num * 30)) ;;
    esac

    # Cross-platform date calculation
    if date -v +1d +%Y-%m-%d &>/dev/null; then
      # macOS
      date -v "+${days}d" "+%Y-%m-%d"
    else
      # Linux
      date -d "+${days} days" "+%Y-%m-%d"
    fi
    return
  fi

  echo "Error: Invalid date format '$input'. Use +7d, +2w, +1m, or YYYY-MM-DD." >&2
  exit 1
}

DUE_DATE=$(parse_date "$DUE_DATE_INPUT")
CREATED_AT=$(date -u "+%Y-%m-%dT%H:%M:%SZ")
TIMESTAMP=$(date "+%s")
HEX=$(printf '%04x' $((RANDOM % 65536)))
ID="r_${TIMESTAMP}_${HEX}"

# Ensure directory exists
mkdir -p "$(dirname "$REMINDERS_FILE")"

# File locking using mkdir (atomic on all platforms)
LOCK_DIR="${REMINDERS_FILE}.lock"
cleanup() { rmdir "$LOCK_DIR" 2>/dev/null || true; }
trap cleanup EXIT

LOCK_ATTEMPTS=0
while ! mkdir "$LOCK_DIR" 2>/dev/null; do
  LOCK_ATTEMPTS=$((LOCK_ATTEMPTS + 1))
  if [ $LOCK_ATTEMPTS -gt 50 ]; then
    echo "Error: Failed to acquire lock on reminders file." >&2
    exit 1
  fi
  sleep 0.1
done

# Read existing or create new
if [ -f "$REMINDERS_FILE" ]; then
  EXISTING=$(cat "$REMINDERS_FILE")
else
  EXISTING='{"version":1,"reminders":[]}'
fi

# Build new reminder JSON
NEW_REMINDER=$(jq -n \
  --arg id "$ID" \
  --arg summary "$SUMMARY" \
  --arg context "$CONTEXT" \
  --arg project "$PROJECT_DIR" \
  --arg created_at "$CREATED_AT" \
  --arg due_at "$DUE_DATE" \
  --arg source "$SOURCE" \
  '{
    id: $id,
    summary: $summary,
    context: $context,
    project: $project,
    created_at: $created_at,
    due_at: $due_at,
    status: "pending",
    source: $source,
    tags: []
  }')

# Atomic write: append to array, write to temp file, then mv
TEMP_FILE=$(mktemp)
echo "$EXISTING" | jq --argjson new "$NEW_REMINDER" '.reminders += [$new]' > "$TEMP_FILE"
mv "$TEMP_FILE" "$REMINDERS_FILE"

# Output the ID and confirmation
echo "$ID"
echo "Reminder saved: \"$SUMMARY\" due $DUE_DATE"
