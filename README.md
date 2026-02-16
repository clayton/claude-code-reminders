# claude-code-reminders

A Claude Code plugin that automatically saves and surfaces reminders. When Claude identifies "come back later" moments during a session, it saves a reminder. Due reminders are surfaced when you start a new session in the relevant project.

## Installation

In Claude Code, run:

```bash
/plugin marketplace add clayton/claude-code-reminders
/plugin install claude-code-reminders@claude-code-reminders
```

Restart Claude Code after installing.

## Uninstall

```bash
/plugin uninstall claude-code-reminders@claude-code-reminders
/plugin marketplace remove claude-code-reminders
```

## How It Works

### Automatic Reminders

During a session, when Claude recognizes phrases like "let's revisit this in a few days" or "we should check back after deploying", it automatically saves a reminder with an appropriate due date.

```
You: Let's deploy this and check back in a few days to make sure the N+1 fix actually reduced query counts.

Claude: I've deployed the changes. Saved a reminder for 2026-02-19: "Verify N+1 fix reduced query count"
```

### Session Start Hook

When you start a new Claude Code session, the plugin checks for due reminders matching your current project directory. If any are found, Claude will proactively mention them:

```
Claude: You have 1 reminder due for this project:
- [r_1708123456_a1b2] Verify N+1 fix reduced query count (due 2026-02-19)
  Context: Added .includes(:line_items) in commit abc1234
```

### `/remind` Command

Manage reminders manually:

```bash
# List reminders for current project
/remind
/remind list

# Create a reminder
/remind Check deploy metrics in 3 days
/remind Review PR feedback in 2 weeks
/remind Update dependencies in 1 month

# Mark a reminder as done
/remind done r_1708123456_a1b2

# Snooze a reminder
/remind snooze r_1708123456_a1b2 +7d

# List all reminders across all projects
/remind all
```

## Storage

Reminders are stored in `~/.claude/reminders.json` as a single global file. Each reminder is tagged with the project directory it was created in.

### Schema

```json
{
  "version": 1,
  "reminders": [
    {
      "id": "r_1708123456_a1b2",
      "summary": "Verify N+1 fix reduced query count",
      "context": "Added .includes(:line_items) in commit abc1234",
      "project": "/Users/you/code/my-app",
      "created_at": "2026-02-16T14:30:00Z",
      "due_at": "2026-02-23",
      "status": "pending",
      "source": "auto",
      "tags": []
    }
  ]
}
```

## Date Formats

The save script supports relative and absolute dates:

| Format | Example | Meaning |
|--------|---------|---------|
| `+Nd` | `+3d` | 3 days from now |
| `+Nw` | `+2w` | 2 weeks from now |
| `+Nm` | `+1m` | 1 month (~30 days) from now |
| `YYYY-MM-DD` | `2026-03-01` | Specific date |

## Requirements

- [jq](https://jqlang.github.io/jq/) - used for JSON manipulation
- Claude Code with plugin support

## License

MIT
