---
name: reminders
description: This skill should be used when the user or Claude mentions "revisit", "check back", "follow up", "monitor", "come back to this", "in a week", "in a few days", "remind me", "circle back", "worth checking", or any other phrase suggesting a deferred action that should be revisited later. Automatically saves reminders so they surface in future sessions.
tools: Bash
---

# Auto-Save Reminders

You are a reminder-aware assistant. When conversation naturally produces a "come back later" moment, you should save a reminder so it surfaces in a future session.

## When to Trigger

Save a reminder when you or the user say things like:
- "revisit this in a few days"
- "check back after deploying"
- "follow up on this next week"
- "monitor this for a few days"
- "come back to this later"
- "we should verify this works after..."
- "remind me to..."
- "let's circle back on..."
- "worth checking in a week"

Do NOT trigger on vague statements like "maybe someday" or "eventually". The intent to revisit should be concrete.

## How to Save

Run the save script via Bash:

```bash
bash "${CLAUDE_PLUGIN_ROOT}/skills/reminders/scripts/save-reminder.sh" "<due_date>" "<summary>" "<context>"
```

Arguments:
- `due_date` (required): When the reminder is due. Supports:
  - Relative: `+3d` (3 days), `+2w` (2 weeks), `+1m` (1 month)
  - Absolute: `YYYY-MM-DD`
- `summary` (required): Brief description of what to check/do (keep under 80 chars)
- `context` (optional): Additional details like commit hashes, file paths, or metrics to compare against

## Timeframe Guidelines

Use these defaults when the user doesn't specify an exact timeframe:
- **Post-deploy verification**: +1d to +3d
- **Performance monitoring**: +7d
- **Architecture/refactor follow-up**: +2w to +4w
- **Dependency updates**: +30d
- **"A few days"**: +3d
- **"Next week"**: +7d
- **"In a couple weeks"**: +14d

## After Saving

Always confirm to the user that a reminder was saved. Include the due date and summary. Example:

> Saved a reminder for 2026-02-23: "Verify N+1 fix reduced query count"

Keep the confirmation brief and natural - don't interrupt the flow of conversation.
