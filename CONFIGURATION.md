# Configuration
Edit ServerScriptService/AntiHack/Config/Settings. User experience owner is automatically authorized; group-owned games must set GroupId/GroupRanks or explicit Roles. Whitelist keys are numeric UserIds mapped to true. Role order: Owner > Administrator > Moderator > Viewer. Offline punishment is owner-only. Moderator can add strikes and kick lower-privileged online players; administrator can manage temporary bans and strikes; owner can permanently ban/unban. Native Roblox bans cover the universe; alt-account and device enforcement are disabled.
Strike recommendations follow warning, review, kick, 24h, 7d, permanent review. They are recommendations only. Each manual strike weighs 1; expiry is configured in seconds.
Movement allowances must be adjusted per game. Call the gameplay adapter before authorized impulses, teleports, boosts and scripted movement. Noclip is off by default. Monitoring does not automatically punish.
Runtime toggles are local to the current server and reset on restart. Persistent configuration editing/import/export is not provided by this candidate.
Webhooks use an HTTPS endpoint per event. For a relay set RelaySecretName to the configured Creator Hub secret; never put the actual secret in code. Enable HTTP requests. Discord delivery depends on Roblox/Discord connectivity; test in Studio. No external evidence links are created.

