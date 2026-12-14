local DSS=game:GetService("DataStoreService")
local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local store=DSS:GetDataStore(C.DataStore)
local M={}
local function normalize(value)
 if value==nil then return {version=1,strikes={},history={},clips={},audit={}} end
 assert(type(value)=="table" and value.version==1,"Unsupported data schema")
 for _,key in ipairs({"strikes","history","clips","audit"}) do assert(type(value[key])=="table","Invalid profile schema") end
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
function M.read(id)
 return run(Enum.DataStoreRequestType.GetAsync,function() return normalize(store:GetAsync("u:"..id)) end)
end
function M.update(id,fn)
 return run(Enum.DataStoreRequestType.UpdateAsync,function()
  return store:UpdateAsync("u:"..id,function(old)
   local data=normalize(old)
   fn(data)
   return data
  end)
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

