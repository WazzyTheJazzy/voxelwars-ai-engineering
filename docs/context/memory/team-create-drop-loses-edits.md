---
name: team-create-drop-loses-edits
description: A Team Create drop at a play start reconnects Studio with a new studio_id and can lose the last script edits; re-check hashes and re-list the id
metadata:
  node_type: memory
  type: reference
  originSessionId: a062a4e4-8948-4a78-82f8-2ead888cd3c3
  modified: 2026-11-04T05:56:37.063Z
---

On 2026-11-04 Studio's Team Create session dropped at a play start ("RCC 288, shut down this game server for maintenance"). Studio reconnected by itself, the `studio_id` changed, and the agent's most recent batch of script edits (four scripts) was gone from the place. It noticed by hash and pushed them again.

**How to apply:** when a Studio call fails on the id, call `list_roblox_studios` again rather than treating Studio as closed. After any drop, compare script bytes or djb2 against the scratch tree before trusting the place. File > Save at each slice end limits what a drop can cost. See [[studio-large-module-install]] for the module that can't simply be rewritten.
