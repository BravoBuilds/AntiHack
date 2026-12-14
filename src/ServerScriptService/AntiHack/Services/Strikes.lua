local C=require(script.Parent.Parent.Config.Settings)
local D=require(script.Parent.DataStore)
local U=require(script.Parent.Parent.Core.Util)
local M={}
function M.add(id,record)
 return D.update(id,function(data)
  for _,s in ipairs(data.strikes) do
   if s.id==record.id then return end
   assert(s.removed or s.reason~=record.reason or math.abs(s.time-record.time)>=C.StrikeCooldown,"Strike cooldown")
  end
  -- Preserve live strikes. Reject rather than silently dropping an active strike.
  for i=#data.strikes,1,-1 do
   local s=data.strikes[i]
   if #data.strikes>=C.MaxStrikes and (s.expires<=record.time or s.removed) then table.remove(data.strikes,i) end
  end
  assert(#data.strikes<C.MaxStrikes,"Strike capacity")
  table.insert(data.strikes,{id=record.id,time=record.time,expires=record.time+C.StrikeExpiry,weight=record.weight,reason=record.reason,actor=record.actor})
  D.audit(data,record)
 end)
end
function M.remove(id,record,all)
 return D.update(id,function(data)
  for _,s in ipairs(data.strikes) do if all or s.id==record.strikeId then s.removed=true end end
  D.audit(data,record)
 end)
end
function M.recommend(data)
 local count=D.active(data,os.time())
 return C.StrikeActions[math.min(#C.StrikeActions,math.floor(count))] or "None"
end
return M

