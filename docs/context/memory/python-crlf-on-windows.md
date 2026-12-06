---
name: python-crlf-on-windows
description: Python text writes on this Windows PC turn \n into CRLF; repo files are LF (core.autocrlf false), so write with newline="\n" or binary
metadata:
  type: feedback
---

A Python `open(path, "w")` on Aiden's Windows PC writes CRLF line endings, which rewrote every line of
VoxelWars' state.json, buglist.md and three reports in two commits (2026-11-10, fixed in a later commit).

**Why:** the repo keeps LF and `core.autocrlf` is false (CLAUDE.md), so git sees a whole-file change and real diffs vanish.

**How to apply:** in Python use `open(p, "w", encoding="utf-8", newline="\n")` or write bytes; node's `fs.writeFileSync`
keeps `\n`. After any scripted write, check `git diff --stat` for a suspiciously large line count.
