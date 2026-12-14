local Http=game:GetService("HttpService")
local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local S=require(game:GetService("ServerStorage"):WaitForChild("AntiHackPrivate"):WaitForChild("Secrets"))
local M={queue={},logs={},dropped=0}
local function endpoint(kind)
 local url=S.Webhooks[kind]
 if type(url)=="string" and string.match(url,"^https://") then return url end
end
function M.enqueue(kind,fields,severity)
 if not endpoint(kind) or (kind=="Detection" and severity<C.WebhookMinSeverity) then return false end
 if #M.queue>=C.WebhookQueueSize then M.dropped+=1; return false end
 local embed={title="AntiHack | "..kind,color=severity>=4 and 16732192 or 2718207,fields={},footer={text="Place "..game.PlaceId.." | "..game.JobId},timestamp=DateTime.now():ToIsoDate()}
 for k,v in pairs(fields) do
  if #embed.fields>=20 then break end
  table.insert(embed.fields,{name=string.sub(tostring(k),1,100),value=string.sub(tostring(v),1,900),inline=true})
 end
 table.insert(M.queue,{kind=kind,body=Http:JSONEncode({embeds={embed},allowed_mentions={parse={}}}),attempt=0})
 return true
end
function M.status()
 local enabled={}
 for kind in pairs(S.Webhooks) do if endpoint(kind) then table.insert(enabled,kind) end end
 return {enabled=enabled,queued=#M.queue,dropped=M.dropped,logs=table.clone(M.logs)}
end
function M.start()
 task.spawn(function()
  while true do
   local item=table.remove(M.queue,1)
   if item then
    item.attempt+=1
    local ok,res=pcall(function()
     local headers={["Content-Type"]="application/json"}
     if S.RelaySecretName~="" then headers.Authorization=Http:GetSecret(S.RelaySecretName):AddPrefix("Bearer ") end
     return Http:RequestAsync({Url=endpoint(item.kind),Method="POST",Headers=headers,Body=item.body})
    end)
    local status=ok and res.StatusCode or 0
    local success=ok and res.Success
    U.push(M.logs,{kind=item.kind,status=status,success=success==true,time=os.time()},30)
    if not success and item.attempt<C.WebhookRetries and (status==0 or status==429 or status>=500) then
     local delay=2^item.attempt
     if status==429 then
      local retry=tonumber(res.Headers["Retry-After"] or res.Headers["retry-after"])
      if retry then delay=math.clamp(retry,delay,60) end
     end
     task.wait(delay)
     if #M.queue<C.WebhookQueueSize then table.insert(M.queue,item) else M.dropped+=1 end
    end
   end
   task.wait(C.WebhookInterval)
  end
 end)
end
return M

