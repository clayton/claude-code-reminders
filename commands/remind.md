---
allowed-tools:
  - Bash
  - Read
---

# /remind - Manage Reminders

You are handling the `/remind` command. Parse the user's arguments and perform the appropriate action.

The reminders file is at `~/.claude/reminders.json`. The current project directory is the user's current working directory (`pwd`).

## Subcommands

### `/remind` or `/remind list`
List all pending reminders for the current project directory.

Read `~/.claude/reminders.json` and filter for reminders where:
- `status` is `"pending"`
- the current working directory starts with the reminder's `project` field

Display each reminder with its ID, summary, due date, and context (if any). Group by overdue vs upcoming. If no reminders found, say so.

### `/remind all`
List all pending reminders across ALL projects. Group by project directory.

### `/remind done <id>`
Mark a reminder as completed. Use Bash with jq to update the reminder's status:

```bash
jq --arg id "<id>" '(.reminders[] | select(.id == $id)).status = "completed"' ~/.claude/reminders.json > /tmp/reminders_tmp.json && mv /tmp/reminders_tmp.json ~/.claude/reminders.json
```

Confirm which reminder was completed.

### `/remind snooze <id> <duration>`
Reschedule a reminder. The duration uses the same format as save-reminder.sh (`+7d`, `+2w`, `+1m`, or `YYYY-MM-DD`).

Calculate the new due date and update it using jq:

```bash
NEW_DATE=$(bash "${CLAUDE_PLUGIN_ROOT}/skills/reminders/scripts/save-reminder.sh" ... | head -1)
```

Or calculate the date inline and update with jq. Confirm the new due date.

### `/remind <text> in <N> days/weeks/months`
Create a new reminder manually. Parse the natural language to extract:
- The reminder text (summary)
- The timeframe

Then run:
```bash
bash "${CLAUDE_PLUGIN_ROOT}/skills/reminders/scripts/save-reminder.sh" "<due_date>" "<summary>" "" "manual"
```

Examples:
- `/remind Check deploy metrics in 3 days` -> `+3d`, "Check deploy metrics"
- `/remind Review PR feedback in 2 weeks` -> `+2w`, "Review PR feedback"
- `/remind Update dependencies in 1 month` -> `+1m`, "Update dependencies"

## Argument Parsing

The user's input after `/remind` is: $ARGUMENTS

Parse it as follows:
1. If empty or `list` -> list for current project
2. If `all` -> list all projects
3. If starts with `done ` -> mark done, extract ID
4. If starts with `snooze ` -> snooze, extract ID and duration
5. Otherwise -> treat as natural language reminder creation, look for "in N days/weeks/months" pattern
