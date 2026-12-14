local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local E=require(script.Parent.Parent.Core.Engine)
local D=require(script.Parent.DataStore)
local S=require(script.Parent.Strikes)
local B=require(script.Parent.Bans)
local W=require(script.Parent.Webhooks)
local Ev=require(script.Parent.Evidence)
local ConfigService=require(script.Parent.Configuration)
local P=require(script.Parent.Parent.Security.Permissions)
local L=require(script.Parent.Parent.Security.RateLimiter)
local M={audit={},kicks=0,bans=0}
local buckets,busy,targetBusy={},{},{}
local reasons={Cheating=true,RemoteAbuse=true,RulesViolation=true,ReviewConfirmed=true}
local function result(ok,data) return {ok=ok,data=data} end
local function snapshot(p)
 local players={}
 for _,v in ipairs(Players:GetPlayers()) do
  local s=E.sessions[v]
  table.insert(players,{id=v.UserId,name=v.Name,age=v.AccountAge,ping=math.floor(v:GetNetworkPing()*1000),risk=math.floor(s and s.risk or 0),role=P.role(v)})
 end
 local clips={}
 for _,clip in ipairs(Ev.clips) do table.insert(clips,{id=clip.id,userId=clip.userId,kind=clip.kind,time=clip.time}) end
 return {role=P.role(p),players=players,incidents=table.clone(E.incidents),clips=clips,total=E.total,kicks=M.kicks,bans=M.bans,enabled=C.Enabled,detections=table.clone(C.EnabledDetections),audit=table.clone(M.audit),webhook=W.status(),pending=#E.pending,dropped=E.dropped,configStatus=ConfigService.status,configRevision=ConfigService.revision}
end
local function audit(record)
 U.push(M.audit,record,60)
 W.enqueue("Moderator",{Action=record.action,Actor=record.actor,Target=record.target or "server",Reason=record.reason or "Configuration"},3)
end
local function dispatch(p,action,id,value,reason)
 if type(action)~="string" or not P.can(p,action) then return result(false,"Denied") end
 if action=="snapshot" then return result(true,snapshot(p)) end
 if action=="webhookTest" then return result(W.enqueue("Test",{Actor=p.UserId},1),"Test queued if configured") end
 if action=="setting" then
  if type(id)~="string" or type(value)~="boolean" then return result(false,"Invalid setting") end
  if id~="Global" and C.EnabledDetections[id]==nil then return result(false,"Unknown setting") end
  local record={id=Http:GenerateGUID(false),time=os.time(),actor=p.UserId,action="setting:"..id,reason=tostring(value)}
  local ok,message=ConfigService.set(id,value,record)
  if ok then audit(record) end
  return result(ok,message)
 end
 if action=="evidence" then
  if type(id)~="string" or #id~=36 then return result(false,"Invalid evidence ID") end
  local clip=Ev.find(id)
  if clip then return result(true,clip) end
  if not U.userId(value) then return result(false,"Evidence unavailable") end
  local ok,data=D.read(value)
  if ok then for _,saved in ipairs(data.clips) do if saved.id==id then return result(true,saved) end end end
  return result(false,"Evidence unavailable")
 end
 if not U.userId(id) then return result(false,"Invalid UserId") end
 if action=="history" then
  local ok,data=D.read(id)
  if not ok then return result(false,"Data unavailable") end
  return result(true,{strikes=data.strikes,total=D.active(data,os.time()),history=data.history,audit=data.audit,recommendation=S.recommend(data),clips=(function() local list={} for _,clip in ipairs(data.clips) do table.insert(list,{id=clip.id,userId=clip.userId,kind=clip.kind,time=clip.time}) end return list end)()})
 end
 if action=="spectate" then return result(Players:GetPlayerByUserId(id)~=nil,id) end
 if not P.target(p,id) or targetBusy[id] then return result(false,"Protected or busy target") end
 if not reasons[reason] then return result(false,"Select a valid reason") end
 targetBusy[id]=true
 local worked,reply=pcall(function()
  local record={id=Http:GenerateGUID(false),time=os.time(),actor=p.UserId,target=id,action=action,reason=reason}
  local ok,message
  if action=="strike" then
   record.weight=1
   ok,message=S.add(id,record)
  elseif action=="removeStrike" or action=="reset" then
   if action=="removeStrike" and (type(value)~="string" or #value~=36) then return result(false,"Invalid strike ID") end
   record.strikeId=value
   ok,message=S.remove(id,record,action=="reset")
  elseif action=="kick" or action=="ban24" or action=="ban7" or action=="permanent" or action=="unban" then
   -- Persist intent first. Storage failure must not trigger a punishment.
   local target=Players:GetPlayerByUserId(id)
   if action=="kick" and not target then return result(false,"Player offline") end
   record.phase="intent"
   ok,message=D.update(id,function(data) D.audit(data,record) end)
   if not ok then return result(false,"Audit persistence unavailable") end
   if action=="kick" then
    if not target.Parent then return result(false,"Player left") end
    target:Kick("Violation of experience rules."); M.kicks+=1;ok=true;message="Kicked"
   elseif action=="unban" then ok,message=B.remove(id)
   else
    ok,message=B.apply(id,({ban24=86400,ban7=604800,permanent=-1})[action],reason)
    if ok then M.bans+=1 end
   end
   local outcome=table.clone(record);outcome.id=Http:GenerateGUID(false);outcome.phase=ok and "success" or "failed"
   local saved=D.update(id,function(data) D.audit(data,outcome) end)
   if not saved then audit(outcome);return result(ok,(message or "Action finished").."; outcome audit not persisted") end
  else return result(false,"Unknown action") end
  if not ok then return result(false,"Operation failed; check server storage or API") end
  audit(record)
  local kind=({strike="Strike",kick="Kick",ban24="TemporaryBan",ban7="TemporaryBan",permanent="PermanentBan",unban="Unban"})[action]
  if kind then W.enqueue(kind,{Actor=p.UserId,Target=id,Reason=reason},4) end
  return result(true,"Action completed")
 end)
 targetBusy[id]=nil
 if not worked then warn("[AntiHack] Moderator action failed");return result(false,"Operation failed") end
 return reply
end
function M.bind(remote)
 remote.OnServerInvoke=function(p,action,id,value,reason)
  if not L.allow(buckets,p,os.clock(),2,5) or busy[p] then return result(false,"Rate limited") end
  if (id~=nil and type(id)~="number" and (type(id)~="string" or #id>80)) or (value~=nil and type(value)~="boolean" and type(value)~="number" and (type(value)~="string" or #value>80)) or (reason~=nil and (type(reason)~="string" or #reason>40)) then return result(false,"Invalid arguments") end
  busy[p]=true
  local ok,data=pcall(dispatch,p,action,id,value,reason)
  busy[p]=nil
  if not ok then warn("[AntiHack] Admin request failed");return result(false,"Internal error") end
  return data
 end
 Players.PlayerRemoving:Connect(function(p) buckets[p]=nil;busy[p]=nil end)
end
return M

