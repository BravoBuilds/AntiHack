# Installation

## Rojo
1. Install Rojo and its Studio plugin.
2. Run `rojo serve default.project.json` in this repository.
3. Connect Studio and sync into a test place. Check for name conflicts with any existing AntiHack.
4. Configure server-only roles and movement allowances before publishing.
5. Enable Studio API access only in a dedicated test experience; enable HTTP requests for configured webhooks and Players.BanningEnabled for native bans.
6. Start a server with two clients, sign in as an authorized test account, and press RightShift.

## Manual
Replicate src directory names as folders in their named Roblox services. Bootstrap.server.lua is a Script, Dashboard.client.lua and Notice.client.lua are LocalScripts, all other .lua files are ModuleScripts. Create StarterGui/AntiHackDashboard as ScreenGui with Enabled=false and ResetOnSpawn=false. Remotes are created at startup.
ServerStorage/AntiHackPrivate/Secrets is a ModuleScript; configure secrets only in a private deployment copy. Do not commit credentials.
The test runner is a ModuleScript outside the production tree; require it from a temporary server Script in a test place.

Use a separate DataStore name for testing. Do not deploy moderation without the acceptance tests.

