local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Util)
local Risk=require(script.Parent.Risk)
local E=require(script.Parent.Parent.Services.Evidence)
local W=require(script.Parent.Parent.Services.Webhooks)
local D=require(script.Parent.Parent.Services.DataStore)
local M={sessions={},incidents={},pending={},total=0,dropped=0}
local modules={}
for _,module in ipairs(script.Parent.Parent.Detections:GetChildren()) do
 if module:IsA("ModuleScript") then
  local detector=require(module)
  if detector.kind~="event" then table.insert(modules,detector) end
 end
end
local function queue(item)
 if #M.pending>=C.MaxPendingWrites then M.dropped+=1; return end
 table.insert(M.pending,item)
end
function M.start()
 task.spawn(function()
  while true do
   local item=table.remove(M.pending,1)
   if item then
    local ok=D.update(item.userId,function(data)
     local list=item.clip and data.clips or data.history
     for _,entry in ipairs(list) do if entry.id==item.value.id then return end end
     U.push(list,item.value,item.clip and C.MaxStoredClips or C.MaxHistory)
    end)
    if not ok then M.dropped+=1 end
   end
   task.wait(0.5)
  end
 end)
end
function M.join(player)
 if M.sessions[player] then return end
 M.sessions[player]={risk=0,signals={},cooldown={},buffer={},grace=os.clock()+C.SpawnGrace,air=0,airJumps=0}
end
local function finish(player,s)
 local clip=E.finish(s)
 if clip then queue({userId=player.UserId,clip=true,value=clip}) end
end
function M.leave(player)
 local s=M.sessions[player]
 if s then finish(player,s) end
 M.sessions[player]=nil
end
function M.exempt(player,seconds)
 local s=M.sessions[player]
 if s and U.finite(seconds) then s.grace=math.max(s.grace,os.clock()+math.clamp(seconds,0,60)); s.previous=nil end
end
function M.flag(player,name,severity,confidence)
 local s=M.sessions[player]
 if not s or not C.Enabled or C.Whitelist[player.UserId] or not C.EnabledDetections[name] then return end
 local now=os.clock()
 if (s.cooldown[name] or 0)>now then return end
 s.cooldown[name]=now+C.Cooldown
 s.signals[name]=now
 local independent=0
 for kind,t in pairs(s.signals) do if now-t<60 then independent+=1 else s.signals[kind]=nil end end
 local ping=player:GetNetworkPing()
 s.risk=Risk.add(s.risk,severity,confidence,independent,ping)
 local incident={id=Http:GenerateGUID(false),userId=player.UserId,name=player.Name,kind=name,severity=severity,confidence=confidence,risk=s.risk,time=os.time(),ping=ping,jobId=game.JobId,placeId=game.PlaceId}
 incident.evidenceId=E.begin(s,incident)
 M.total+=1
 U.push(M.incidents,incident,60)
 queue({userId=player.UserId,value=incident})
 W.enqueue("Detection",{Username=player.Name,DisplayName=player.DisplayName,UserId=player.UserId,Profile="https://www.roblox.com/users/"..player.UserId.."/profile",Detection=name,Confidence=confidence,Risk=math.floor(s.risk),Severity=severity,Ping=ping,IncidentId=incident.id,EvidenceId=incident.evidenceId},severity)
 return incident
end
function M.sample(player,dt)
 local s=M.sessions[player]
 if not s then return end
 s.risk=Risk.decay(s.risk,dt,C.RiskDecayPerSecond)
 if s.capture and os.clock()>=s.capture.deadline then finish(player,s) end
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health<=0 then s.previous=nil; return end
 if not U.vector(root.Position) or not U.vector(root.AssemblyLinearVelocity) then s.previous=nil; return end
 if s.character~=character then
  finish(player,s)
  s.character=character;s.previous=nil;s.buffer={};s.air=0;s.airJumps=0;s.grace=os.clock()+C.SpawnGrace
 end
 E.sample(s,root,humanoid)
 local prev=s.previous
 local pos=root.Position
 local velocity=root.AssemblyLinearVelocity
 s.previous={position=pos,velocity=velocity,state=humanoid:GetState()}
 local ping=player:GetNetworkPing()
 if not prev or dt>C.MaxSampleGap or ping>C.MaxPing or os.clock()<s.grace or humanoid.SeatPart or root.Anchored or humanoid.Sit then
  s.air=0;s.airJumps=0;return
 end
 local state=humanoid:GetState()
 if state==Enum.HumanoidStateType.Swimming or state==Enum.HumanoidStateType.Climbing or state==Enum.HumanoidStateType.PlatformStanding then s.air=0;s.airJumps=0;return end
 if humanoid.FloorMaterial==Enum.Material.Air then
  s.air+=dt
  if prev.velocity.Y<0 and velocity.Y>12 then s.airJumps+=1 end
 else s.air=0;s.airJumps=0 end
 local delta=pos-prev.position
 local ray=RaycastParams.new()
 ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={character};ray.RespectCanCollide=true
 local ctx={config=C,horizontal=Vector3.new(delta.X,0,delta.Z).Magnitude/dt,distance=delta.Magnitude,velocity=velocity,acceleration=(velocity-prev.velocity).Magnitude/dt,air=s.air,airJumps=s.airJumps,humanoid=humanoid,ping=ping,previousPosition=prev.position,position=pos,raycast=ray}
 for _,module in ipairs(modules) do
  if C.Enabled and C.EnabledDetections[module.name] and not C.Whitelist[player.UserId] then
   local ok,detected=pcall(module.check,ctx)
   if ok and detected then M.flag(player,module.name,module.severity,module.confidence) end
  end
 end
end
return M

