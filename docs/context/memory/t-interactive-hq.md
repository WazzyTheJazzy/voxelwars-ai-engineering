---
name: t-interactive-hq
description: "Aiden's HQ page (claude.ai artifact) is his single interface for every T-Interactive project; read answers at run start, update card at run end"
metadata:
  node_type: memory
  type: reference
  originSessionId: ed9fd4a0-00cb-4f6c-b501-6260e1c133b8
  modified: 2026-10-15T21:42:20.656Z
---

HQ: https://claude.ai/artifact/J64JWkM6Pb5Bcom3yYVQCJ (private; built 2026-10-15). Aiden asked for one modular interface covering the Roblox games and splat.ai, in the company theme (logo colors), where he can add projects and switch between Roblox projects.

Daily scheduled task `t-interactive-hq-sync` (07:30 local, this PC) refreshes cards and asks read-only; it never touches responses or requests.

Procedure: `T-Interactive/docs/hq.md` (database schema, start-of-run / end-of-run steps, per-project adapters). Page source: `T-Interactive/tools/hq/`. Read/write its data with the ArtifactData tool; read the live page before republishing.

**How to apply:** any session on a T-Interactive project starts by reading Aiden's HQ answers and requests for that project and ends by updating its card. Answers record decisions; outward or irreversible actions still need his confirmation in chat. splat.ai PR approvals stay his own GitHub acts. Related: [[aiden-publishes-on-gates-passed]], [[oneshot-release-strategy]].
