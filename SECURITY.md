# Security review notes
- Treat all clients as untrusted. Administrative requests use server-derived roles, action permission checks, target hierarchy, argument type checks, rate limits and serialized target operations within a server.
- Remote gateway validates and rate limits only registered remotes. Remove other listeners before adopting it. Never grant inventory, money, damage or purchases from client claims.
- Movement signals use replicated physics and are heuristics. They do not automatically trigger strikes or bans. Server grace, seats, spawn, network ping and sample gaps reduce false positives but cannot eliminate them.
- Persistent player data uses UpdateAsync, bounded histories and retries. Native ban and audit writes are separate operations; cross-server administrative action ordering is not atomic. A failed intent write blocks manual punishment; a failed outcome write is disclosed.
- Replay is a position marker reconstruction, not video, map or full combat replay. Local incident/clip queues are bounded; dropped writes and shutdown losses remain possible. Data is sampled from server-observed replicated character state.
- DataStore history is count-bounded; expired strikes remain until capacity pruning. Time-based deletion and global audit retention are not implemented.
- Roles are cached per join. Rejoin after role changes. Failed group verification leaves online roles unresolved; owner-only offline moderation checks group membership before proceeding. Persistent config revisions are applied monotonically; sync is eventual, not instantaneous. Webhooks contain player identifiers; configure a restricted destination and disclose retention in the experience's privacy notice.
- No runtime tests were executed in this environment. Complete the Studio checklist before enabling moderation in a live experience.

