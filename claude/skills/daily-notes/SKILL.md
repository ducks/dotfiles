---
name: daily-notes
description: This skill should be used when the user asks to "update notes", "update daily notes", "add to notes", "log this", or wants to record work done during the current session into daily development notes.
version: 20260328
argument-hint: [topic to add]
---

# Daily Notes Skill

Maintain daily development notes that track work done across projects.
Notes live in `~/claude/notes/{year}/{date}.md`.

## Instructions

### Step 1: Determine the Date

Use today's date to construct the file path:
- Format: `~/claude/notes/YYYY/YYYY-MM-DD.md`
- Example: `~/claude/notes/2026/2026-03-28.md`

### Step 2: Check for Existing Notes

Read the file if it exists. If it doesn't exist, create it with a
top-level heading using the date:

```
# YYYY-MM-DD
```

### Step 3: Add or Update Content

Each piece of work gets an H2 section. Use this format:

```markdown
# YYYY-MM-DD

## Project Name: Short Description of Work

Brief summary of what was done, why, and any important context.
Write in past tense. Keep it factual and concise.

Key technical details go here. Mention specific approaches, trade-offs,
or decisions made. If there were false starts or debugging, mention the
root cause and fix.

Key files:
- `path/to/important/file.rb`
- `path/to/other/file.js`

Commit: `abc1234`
Status: CI green, merged / waiting on review / etc.
```

### Writing Style

- Wrap text to 80 characters
- Use backticks for variable names, file paths, and code references
- No emoji
- Past tense for completed work
- Be specific about technical details (error messages, root causes, etc.)
- Include branch names, PR links, and commit hashes when available
- Mention CI status and any fixes needed along the way
- Use sub-headings (H3) to break up longer entries with multiple phases

### What NOT to Include

- Time estimates or durations
- Filler or fluff ("today was productive", "after much deliberation")
- Redundant context the reader would already know
- Documentation-style explanations of well-known concepts

### Multiple Entries

A single day's file can have many H2 sections for different pieces of
work. Append new sections at the end. Don't modify existing sections
unless the user asks to update them.

### If the User Says "update notes"

Review the current conversation for work that was done and hasn't been
logged yet. Summarize it into one or more H2 sections and append to
the day's file. If unsure what to log, ask.
