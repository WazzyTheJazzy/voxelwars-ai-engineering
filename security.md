# security.md

The security considerations and requirements are in
**[`docs/security.md`](docs/security.md)**.

It covers the threats to a Roblox game, the mechanisms that answer each one (server authority,
rate limits, input validation, a single receipt handler, regional policy that fails closed, save
safety, secrets handling), the automated gates, what code review actually found and how each
finding was resolved, the risks still open, and the security of the AI workflow itself.

The standing security rules given to every AI agent are in [`CLAUDE.md`](CLAUDE.md) under
"CONSTRAINTS" and in [`.claude/agents/luau-notes.md`](.claude/agents/luau-notes.md).
