# Acceptance checklist (not yet executed)
1. Require tests/TestRunner in a Studio server Script; verify assertions.
2. Sync with Rojo and check Script Analysis and Output for errors. Confirm no public server config or secret module.
3. Test Viewer, Moderator, Administrator, Owner, and an unauthorized client; attempt direct remote calls, invalid IDs, malformed tables, spam, protected targets, and offline targets.
4. Test respawn, seats, climbing, swimming, high latency, server lag, legitimate teleport, launch pads, knockback, and speed boosts. Compare evidence and tune settings.
5. Verify temporary/permanent bans and unban using test accounts only; check across two published test servers, datastore failures and native ban errors.
6. Verify weighted strike persistence, expiry, reset, duplicate/cooldown rejection, cached counts, and simultaneous cross-server updates. Test notes/text filtering, native ban-history display, and evidence review. Test queue limits and shutdown.
7. Test Discord/relay success, disabled HTTP, 429, 5xx, retry exhaustion and secret redaction.
8. Verify every dashboard tab, input, confirmation, replay, spectate and camera restore at different screen sizes. Verify stored evidence after reconnect.
9. Test runtime toggle persistence and propagation across two servers, including failed DataStore or MessagingService operations.
10. Test confirmed-event policy in Monitor, StrikeOnly and Enforce with isolated test accounts; test duplicates, unavailable storage, cooldown, evidence, temporary-ban opt-in and manual permanent review. Never activate enforcement on movement heuristics.
11. Load-test with expected player count; monitor Script Performance, memory and DataStore budgets.

