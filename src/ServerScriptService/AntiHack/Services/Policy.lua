local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local C=require(script.Parent.Parent.Config.Settings)
local E=require(script.Parent.Parent.Core.Engine)
local D=require(script.Parent.DataStore)
local S=require(script.Parent.Strikes)
local B=require(script.Parent.Bans)
local W=require(script.Parent.Webhooks)
local U=require(script.Parent.Parent.Core.Util)
local M={queue={},dropped=0,kicks=0,bans=0}
local notice
local detectors={}
for _,module in ipairs(script.Parent.Parent.Detections:GetChildren()) do
 if module:IsA("ModuleScript") then
  local detector=require(module)
  if detector.kind=="event" then detectors[detector.name]=detector end
 end
end
-- Called exclusively by game server code after verifying a specific authoritative invariant.
-- Never use an untrusted client-generated event ID or simply forward rejected client requests.
function M.report(player,category,eventId)
 if typeof(player)~="Instance" or not player:IsA("Player") or player.Parent~=Players then return false,"Invalid player" end
 if type(category)~="string" or type(eventId)~="string" or #eventId<1 or #eventId>64 or not string.match(eventId,"^[%w_:%-]+$") then return false,"Invalid server event ID" end
 local detector=detectors["Confirmed"..category]
 if not detector or not detector.check({serverVerified=true,category=category}) then return false,"Unknown category" end
 local incident=E.flag(player,detector.name,detector.severity,detector.confidence)
 if not incident then return false,"Detection disabled, exempt or cooling down" end
 if C.PunishmentMode~="StrikeOnly" and C.PunishmentMode~="Enforce" then return true,"Logged in monitoring mode" end
 if #M.queue>=C.MaxAutoQueue then M.dropped+=1;return false,"Automatic strike queue full" end
 table.insert(M.queue,{id=Http:GenerateGUID(false),eventId=eventId,time=os.time(),actor=0,target=player.UserId,action="automaticStrike",reason=detector.name,evidenceId=incident.evidenceId})
 return true,"Queued for persistent validation"
end
local function warnPlayer(id,message)
 local player=Players:GetPlayerByUserId(id)
 if player and notice then notice:FireClient(player,message) end
end
local function process(record)
 if not C.Enabled or C.Whitelist[record.target] or not C.EnabledDetections[record.reason] or (C.PunishmentMode~="StrikeOnly" and C.PunishmentMode~="Enforce") then return end
 local ok,data=S.confirmed(record.target,record)
 if not ok then M.dropped+=1;return end
 local owned
 for _,strike in ipairs(data.strikes) do if strike.id==record.id then owned=strike;break end end
 if not owned then return end
 D.notifyStrikes(record.target)
 local recommended=owned.recommended
 local outcome="Recorded"
 if recommended=="Warning" then
  warnPlayer(record.target,"A rule violation was recorded. Contact moderators if you believe this is incorrect.")
 elseif recommended=="Review" or recommended=="PermanentReview" then
  W.enqueue("Moderator",{Action="Review required",Target=record.target,EvidenceId=record.evidenceId},4)
 elseif C.PunishmentMode=="Enforce" and recommended=="Kick" then
  local player=Players:GetPlayerByUserId(record.target)
  if player then player:Kick("Repeated violations of experience rules.");M.kicks+=1;outcome="Kicked" end
 elseif C.PunishmentMode=="Enforce" and C.AutoTempBanEnabled and (recommended=="Ban24h" or recommended=="Ban7d") then
  local duration=C.BanDurations[recommended]
  if U.finite(duration) and duration%1==0 and duration>0 then
   local applied=B.apply(record.target,duration,record.reason)
   outcome=applied and "TemporaryBan" or "BanFailed"
   if applied then M.bans+=1 end
  end
 end
 local audit={id=Http:GenerateGUID(false),time=os.time(),actor=0,target=record.target,action="automaticOutcome",reason=outcome,evidenceId=record.evidenceId}
 local saved=D.update(record.target,function(profile) D.audit(profile,audit) end)
 if not saved then M.dropped+=1 end
 W.enqueue("Strike",{Target=record.target,EvidenceId=record.evidenceId,CurrentStrikes=D.active(data,os.time()),Recommended=recommended,Outcome=outcome},4)
 if outcome=="Kicked" then W.enqueue("Kick",{Target=record.target,Reason=record.reason},4) end
 if outcome=="TemporaryBan" then W.enqueue("TemporaryBan",{Target=record.target,Reason=record.reason},4) end
end
function M.start(remote)
 notice=remote
 task.spawn(function()
  while true do
   local record=table.remove(M.queue,1)
   if record then
    local ok=pcall(process,record)
    if not ok then M.dropped+=1;warn("[AntiHack] automatic policy processing failed") end
   end
   task.wait(1)
  end
 end)
end
return M
