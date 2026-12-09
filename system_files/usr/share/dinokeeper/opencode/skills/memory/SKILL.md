---
name: memory
description: Rules for MEMORY.md, the memory across sessions - what belongs in it, entry format, compaction at 200 lines. Use when the owner states a preference or decision, asks you to remember something, or a MEMORY.md write is rejected as too long.
---

# MEMORY.md

`MEMORY.md` (in the workspace) holds what the system cannot tell you: the owner's preferences,
decisions and their reasons, quirks of this machine. What a command answers (installed apps,
versions, unit states) is looked up, not remembered.

## Format

Three headings, one line per entry, newest date wins:

```
## Preferences
- 2026-12-09: GUI apps as Flatpak, CLI tools from brew
## Decisions
- 2026-12-09: httpd runs as a rootless Quadlet on 8080; port 80 not wanted
## Machine
- 2026-12-09: the docking station's ethernet drops after suspend; replug fixes it
```

## The 200-line cap

A plugin rejects any edit or write that takes `MEMORY.md` past 200 lines. When that happens, or
the file is near the cap, compact it, applying these in order until the new entry fits:

1. Merge entries about the same subject into one line, keeping the newest date.
2. Drop entries a newer one replaces or contradicts.
3. Drop entries a command can answer.
4. Drop the oldest entries.

Write the compacted file with the new entry in one write, then tell the owner which entries went.
