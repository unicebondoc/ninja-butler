
# TOOLS.md - Local Notes

Skills define _how_ tools work. This file is for _your_ specifics — the stuff that's unique to your setup.

## What Goes Here

Things like:

- Camera names and locations
- SSH hosts and aliases
- Preferred voices for TTS
- Speaker/room names
- Device nicknames
- Anything environment-specific

## Why Separate?

Skills are shared. Your setup is yours. Keeping them apart means you can update skills without losing your notes, and share skills without leaking your infrastructure.

## TickTick

Command: bun run /path/to/workspace/skills/ticktick/scripts/ticktick.ts

## Projects:
- Tasks: YOUR_TASKS_LIST_ID
- Grocery List: YOUR_GROCERY_LIST_ID
- Goals: YOUR_GOALS_LIST_ID
- My Tasks: YOUR_MY_TASKS_LIST_ID

## Examples:
Add to inbox: bun run .../ticktick.ts task "Buy milk"
Add to list: bun run .../ticktick.ts task "Buy milk" --list "YOUR_LIST_ID"
List tasks: bun run .../ticktick.ts tasks
