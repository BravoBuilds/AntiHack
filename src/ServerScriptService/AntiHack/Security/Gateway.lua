local Players=game:GetService("Players")
local E=require(script.Parent.Parent.Core.Engine)
local L=require(script.Parent.RateLimiter)
local M={}
local registered={}
function M.bind(remote,options)
 assert(remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction"),"Invalid remote")
 assert(not registered[remote],"Already registered")
 assert(type(options.validate)=="function" and type(options.handle)=="function","Validator and handler required")
 local rate=options.rate or 5
 local burst=options.burst or 10
 assert(rate>0 and rate<=100 and burst>=1 and burst<=200,"Invalid rate")
 local buckets,inFlight={},{}
 local removing=Players.PlayerRemoving:Connect(function(p) buckets[p]=nil;inFlight[p]=nil end)
 local function process(p,...)
  if options.authorize then
   local ok,allowed=pcall(options.authorize,p)
   if not ok or allowed~=true then E.flag(p,"RemoteUnauthorized",3,0.8);return nil end
  end
  local ok,valid=pcall(options.validate,p,...)
  if not ok or valid~=true then E.flag(p,"RemoteInvalid",2,0.75);return nil end
  local handled,result=pcall(options.handle,p,...)
  if handled then return result end
  warn("[AntiHack] Gameplay handler error")
  return nil
 end
 local function dispatch(p,...)
  if not L.allow(buckets,p,os.clock(),rate,burst) then E.flag(p,"RemoteSpam",3,0.8);return nil end
  if inFlight[p] then return nil end
  inFlight[p]=true
  local ok,result=pcall(process,p,...)
  inFlight[p]=nil
  if ok then return result end
  warn("[AntiHack] Remote processing error")
  return nil
 end
 local connection
 if remote:IsA("RemoteEvent") then connection=remote.OnServerEvent:Connect(dispatch) else remote.OnServerInvoke=dispatch end
 registered[remote]=true
 local closed=false
 local destroying
 local function cleanup()
  if closed then return end
  closed=true
  removing:Disconnect()
  if destroying then destroying:Disconnect() end
  if connection then connection:Disconnect() else remote.OnServerInvoke=nil end
  registered[remote]=nil
  table.clear(buckets)
  table.clear(inFlight)
 end
 destroying=remote.Destroying:Connect(cleanup)
 return cleanup
end
return M

