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

