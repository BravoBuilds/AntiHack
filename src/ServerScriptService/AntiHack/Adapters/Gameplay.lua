-- Server-only integration API. Derive damage, prices, ownership and cooldowns from server state.
local U=require(script.Parent.Parent.Core.Util)
local E=require(script.Parent.Parent.Core.Engine)
local G=require(script.Parent.Parent.Security.Gateway)
local Policy=require(script.Parent.Parent.Services.Policy)
local M={}
function M.authorizeMovement(player,seconds) E.exempt(player,seconds) end
function M.bind(remote,options) return G.bind(remote,options) end
function M.reportConfirmed(player,category,eventId) return Policy.report(player,category,eventId) end
function M.withinDistance(player,target,maxDistance)
 if typeof(target)~="Instance" or not target:IsA("BasePart") or not target:IsDescendantOf(workspace) or not U.finite(maxDistance) or maxDistance<0 then return false end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 return root~=nil and root:IsA("BasePart") and U.vector(root.Position) and U.vector(target.Position) and (root.Position-target.Position).Magnitude<=maxDistance
end
function M.clearLine(player,target,maxDistance)
 if not M.withinDistance(player,target,maxDistance) then return false end
 local root=player.Character.HumanoidRootPart
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={player.Character}
 local hit=workspace:Raycast(root.Position,target.Position-root.Position,params)
 return not hit or hit.Instance==target or (target.Parent and target.Parent:IsA("Model") and hit.Instance:IsDescendantOf(target.Parent))
end
return M

