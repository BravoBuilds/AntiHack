# AntiHack — rebuild candidate

Server-authoritative Roblox anti-cheat foundation. This branch is an implementation candidate, not a fully validated production release.

- Eight independent movement heuristics; never used for automatic punishment. Optional server-confirmed policy integration with monitoring as the safe default; no claims of reliable detection from client-owned physics.
- Server-only configuration, RBAC, bounded telemetry and replay, persisted player incident/strike history, native universe bans, guarded gameplay remote integration and queued webhooks.
- Nine dashboard tabs, manual moderation and persistent runtime toggles synchronized across servers.
- No exploit dependencies; no copied cheat logic.

See INSTALLATION.md, CONFIGURATION.md, SECURITY.md and docs/STUDIO-TESTS.md. Game-specific inventory, currency, combat and automation validation must be integrated with the game's authoritative state.

