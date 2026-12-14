local DSS=game:GetService("DataStoreService")
local Messaging=game:GetService("MessagingService")
local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local store=DSS:GetDataStore(C.DataStore)
local M={}
local tracked,pending={},{}
local topic="AntiHackStrikesV2"
local function normalize(value)
 if value==nil then return {version=1,revision=0,strikes={},history={},clips={},audit={}} end
 assert(type(value)=="table" and value.version==1,"Unsupported data schema")
 for _,key in ipairs({"strikes","history","clips","audit"}) do assert(type(value[key])=="table","Invalid profile schema") end
 value.revision=tonumber(value.revision) or 0
 return value
end
local function run(kind,fn)
 for i=1,3 do
  if DSS:GetRequestBudgetForRequestType(kind)>0 then
   local ok,result=pcall(fn)
   if ok then return true,result end
  end
  if i<3 then task.wait(2^(i-1)) end
 end
 return false,"DataStore unavailable"
end
local function cache(id,data)
 local entry=tracked[id]
 if entry and data.revision>=(entry.revision or -1) then
  entry.revision=data.revision
  entry.strikes=data.strikes
 end
end
local function prune(data,now)
 for _,key in ipairs({"history","audit","clips"}) do
  local cutoff=now-(key=="clips" and C.EvidenceRetention or C.HistoryRetention)
  for i=#data[key],1,-1 do if data[key][i].time<cutoff then table.remove(data[key],i) end end
 end
 for i=#data.strikes,1,-1 do
  local s=data.strikes[i]
  if (s.removed or s.expires<=now) and s.time<now-C.HistoryRetention then table.remove(data.strikes,i) end
 end
end
function M.read(id)
 local ok,data=run(Enum.DataStoreRequestType.GetAsync,function() return normalize(store:GetAsync("u:"..id)) end)
 if ok then prune(data,os.time());cache(id,data) end
 return ok,data
end
function M.update(id,fn)
 local now=os.time()
 local ok,data=run(Enum.DataStoreRequestType.UpdateAsync,function()
  return store:UpdateAsync("u:"..id,function(old)
   local data=normalize(old)
   prune(data,now)
   fn(data)
   data.revision+=1
   return data
  end)
 end)
 if ok then cache(id,data) end
 return ok,data
end
function M.track(id)
 tracked[id]={}
 pending[id]=true
end
function M.untrack(id)
 tracked[id]=nil
 pending[id]=nil
end
function M.cachedStrikes(id)
 local entry=tracked[id]
 if not entry or not entry.strikes then return nil end
 return M.active(entry,os.time())
end
function M.notifyStrikes(id)
 task.spawn(function()
  pcall(function() Messaging:PublishAsync(topic,{userId=id}) end)
 end)
end
function M.start()
 task.spawn(function()
  pcall(function()
   Messaging:SubscribeAsync(topic,function(message)
    local data=message.Data
    if type(data)=="table" and U.userId(data.userId) and tracked[data.userId] then pending[data.userId]=true end
   end)
  end)
  local last=os.clock()
  while true do
   if os.clock()-last>=120 then
    for id in pairs(tracked) do pending[id]=true end
    last=os.clock()
   end
   local id=next(pending)
   if id then pending[id]=nil; if tracked[id] then M.read(id) end end
   task.wait(1)
  end
 end)
end
function M.active(data,now)
 local total=0
 for _,s in ipairs(data.strikes) do if s.expires>now and not s.removed then total+=s.weight end end
 return total
end
function M.audit(data,record)
 for _,existing in ipairs(data.audit) do if existing.id==record.id then return end end
 U.push(data.audit,record,C.MaxHistory)
end
return M

