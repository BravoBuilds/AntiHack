local C=require(script.Parent.Parent.Config.Settings)
local P={}
local levels={Viewer=1,Moderator=2,Administrator=3,Owner=4}
local roles={}
local GroupService=game:GetService("GroupService")
function P.load(player)
 local role=C.Roles[player.UserId]
 if game.CreatorType==Enum.CreatorType.User and player.UserId==game.CreatorId then role="Owner" end
 if not levels[role] and C.GroupId>0 then
  local ok,rank=pcall(function() return player:GetRankInGroup(C.GroupId) end)
  if not ok then return end -- Unknown membership is not a verified non-staff role.
  if ok then
   for _,name in ipairs({"Owner","Administrator","Moderator","Viewer"}) do
    if rank>=C.GroupRanks[name] then role=name; break end
   end
  end
 end
 if player.Parent then roles[player]=levels[role] and role or "None" end
end
function P.role(player) return roles[player] or "None" end
function P.level(player) return levels[P.role(player)] or 0 end
function P.can(player,action)
 local needed=({snapshot=1,history=1,evidence=1,spectate=2,banHistory=2,note=2,review=2,kick=2,strike=2,removeStrike=3,reset=3,ban24=3,ban7=3,permanent=4,unban=4,setting=3,webhookTest=3})[action]
 return needed~=nil and P.level(player)>=needed
end
function P.target(actor,targetId)
 if actor.UserId==targetId then return false end
 local configured=levels[C.Roles[targetId]] or 0
 if game.CreatorType==Enum.CreatorType.User and targetId==game.CreatorId then return false end
 local target=game:GetService("Players"):GetPlayerByUserId(targetId)
 if target and roles[target]==nil then return false end
 if not target then
  if P.level(actor)<4 then return false end
  if C.GroupId>0 then
   local ok,groups=pcall(function() return GroupService:GetGroupsAsync(targetId) end)
   if not ok then return false end
   for _,group in ipairs(groups) do
    if group.Id==C.GroupId then
     for _,name in ipairs({"Owner","Administrator","Moderator","Viewer"}) do
      if group.Rank>=C.GroupRanks[name] then configured=math.max(configured,levels[name]);break end
     end
     break
    end
   end
  end
 end
 return P.level(actor)>math.max(configured,target and P.level(target) or 0)
end
function P.remove(player) roles[player]=nil end
return P

