# Game integration
Server Script example (replace the target part and remote paths with your own game objects):
```lua
local API = require(game.ServerScriptService.AntiHack.Adapters.Gameplay)
local remote = game.ReplicatedStorage:WaitForChild("Interact")
local target = workspace:WaitForChild("InteractionPart")
API.bind(remote, {
 rate=2, burst=3,
 validate=function(player, ...)
  return select("#", ...)==0 and API.withinDistance(player,target,12)
 end,
 handle=function(player)
  -- Example server-controlled action: activate a known part.
  target:SetAttribute("LastInteractor",player.UserId)
 end,
})
```
For a legitimate teleport call API.authorizeMovement(player, 3) before Character:PivotTo(destination). Use server-derived destinations. For combat, verify the equipped weapon, authoritative cooldown, team/state, range and line of sight, then compute damage on the server. Do not trust client damage or inventory deltas. The adapter exposes withinDistance and clearLine; it does not implement a game-specific combat system.

## Confirmed rule violations
The server-only API.reportConfirmed(player, category, eventId) accepts Combat, Economy, Inventory, Duplication, Interaction and State. Call it only after verifying a real server-owned invariant and use the unique ID from that server operation (not a client ID). It logs in Monitor mode; StrikeOnly records strikes; Enforce may kick and, when explicitly enabled, temporarily ban. No automatic permanent bans. Never call this adapter simply because a player sent malformed or unexpected input. Each game must implement its own authoritative inventory/transaction/weapon/state logic.

