local DSS=game:GetService("DataStoreService")
local Messaging=game:GetService("MessagingService")
local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local store=DSS:GetDataStore(C.DataStore.."_Config")
local key="settings"
local topic="AntiHackConfigV2"
local M={revision=0,dirty=true,status="Loading"}
local function valid(data)
 if type(data)~="table" or not U.finite(data.revision) or data.revision<1 or type(data.enabled)~="boolean" or type(data.detections)~="table" or type(data.audit)~="table" then return false end
 for name in pairs(C.EnabledDetections) do if type(data.detections[name])~="boolean" then return false end end
 return true
end
local function apply(data)
 if valid(data) and data.revision>M.revision then
  C.Enabled=data.enabled
  for name in pairs(C.EnabledDetections) do C.EnabledDetections[name]=data.detections[name] end
  M.revision=data.revision
 end
end
function M.set(name,enabled,record)
 if DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)<=0 then return false,"Config budget unavailable" end
 local ok,data=pcall(function()
  return store:UpdateAsync(key,function(old)
   if old==nil then old={revision=0,enabled=C.Enabled,detections=table.clone(C.EnabledDetections),audit={}}
   else assert(valid(old),"Invalid config schema") end
   if name=="Global" then old.enabled=enabled else old.detections[name]=enabled end
   old.revision+=1
   U.push(old.audit,record,C.MaxHistory)
   return old
  end)
 end)
 if not ok or not valid(data) then return false,"Config update failed" end
 apply(data)
 M.status="Synchronized"
 local published=pcall(function() Messaging:PublishAsync(topic,{revision=data.revision}) end)
 return true,published and "Saved; cross-server notification sent" or "Saved; periodic sync will pick up change"
end
function M.start()
 task.spawn(function()
  local ok,connection=pcall(function()
   return Messaging:SubscribeAsync(topic,function(message)
    local data=message.Data
    if type(data)=="table" and U.finite(data.revision) and data.revision>M.revision then M.dirty=true end
   end)
  end)
  if ok then M.subscription=connection end
  local last=-math.huge
  while true do
   if M.dirty or os.clock()-last>=60 then
    M.dirty=false
    last=os.clock()
    if DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync)>0 then
     local success,data=pcall(function() return store:GetAsync(key) end)
     if success and (data==nil or valid(data)) then
      if data then apply(data) end
      M.status="Synchronized"
     else M.status="Unavailable; using last known settings" end
    else M.status="Budget unavailable; using last known settings" end
   end
   task.wait(10)
  end
 end)
end
return M
