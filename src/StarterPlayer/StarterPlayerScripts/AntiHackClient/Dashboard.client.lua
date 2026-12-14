local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local p=Players.LocalPlayer
local remote=ReplicatedStorage:WaitForChild("AntiHack"):WaitForChild("Remotes"):WaitForChild("AdminRequest")
local busy=false
local function request(action,id,value,reason)
 if busy then return nil,"Busy" end
 busy=true
 local ok,response=pcall(function() return remote:InvokeServer(action,id,value,reason) end)
 busy=false
 if ok and type(response)=="table" then
  if response.ok then return response.data end
  return nil,tostring(response.data)
 end
 return nil,"Server unavailable"
end
local data
for _=1,5 do data=request("snapshot");if data then break end;task.wait(2) end
if not data then return end
local gui=p:WaitForChild("PlayerGui"):WaitForChild("AntiHackDashboard")
gui.Enabled=true
local colors={bg=Color3.fromRGB(20,22,27),header=Color3.fromRGB(16,18,22),panel=Color3.fromRGB(27,30,37),border=Color3.fromRGB(52,54,62),text=Color3.fromRGB(241,242,245),muted=Color3.fromRGB(174,179,189),blue=Color3.fromRGB(0,105,255)}
local function create(class,parent,props)
 local obj=Instance.new(class)
 for key,value in pairs(props) do obj[key]=value end
 obj.Parent=parent
 return obj
end
local function round(obj,r) create("UICorner",obj,{CornerRadius=UDim.new(0,r or 10)}) end
local function stroke(obj) create("UIStroke",obj,{Color=colors.border,Thickness=1}) end
local function label(parent,text,height)
 return create("TextLabel",parent,{Size=UDim2.new(1,0,0,height or 28),BackgroundTransparency=1,Text=text,TextColor3=colors.text,TextSize=15,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,text,callback,width)
 local b=create("TextButton",parent,{Size=UDim2.new(width or 1,0,0,32),BackgroundColor3=colors.panel,TextColor3=colors.text,Text=text,TextSize=13,Font=Enum.Font.GothamMedium,AutoButtonColor=true})
 round(b,7)
 b.Activated:Connect(callback)
 return b
end
local main=create("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.85,.82),BackgroundColor3=colors.bg,ClipsDescendants=true})
 create("UISizeConstraint",main,{MaxSize=Vector2.new(960,580)})
round(main,18);stroke(main)
local header=create("Frame",main,{Size=UDim2.new(1,0,0,55),BackgroundColor3=colors.header})
local title=label(header,"   AntiHack  |  "..data.role,55);title.TextSize=21;title.Font=Enum.Font.GothamBold
local toggle
local close=button(header,"Close",function() if toggle then toggle() end end,.1)
close.Position=UDim2.new(.89,0,0,12)
local tabs=create("ScrollingFrame",main,{Position=UDim2.new(0,12,0,62),Size=UDim2.new(1,-24,0,38),BackgroundTransparency=1,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.X,ScrollingDirection=Enum.ScrollingDirection.X,ScrollBarThickness=3})
create("UIListLayout",tabs,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,5)})
local status=label(main,"Monitoring",24);status.Position=UDim2.new(0,16,1,-28);status.Size=UDim2.new(1,-32,0,24);status.TextColor3=colors.muted
local body=create("ScrollingFrame",main,{Position=UDim2.new(0,16,0,110),Size=UDim2.new(1,-32,1,-145),BackgroundTransparency=1,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=5})
local page="Overview"
local selected
local history
local replayConnection
local function say(msg) status.Text=tostring(msg) end
local function stopReplay() if replayConnection then replayConnection:Disconnect();replayConnection=nil end end
local function clear()
 stopReplay()
 body:ClearAllChildren()
 create("UIListLayout",body,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
 body.CanvasPosition=Vector2.zero
end
local function input(text)
 local b=create("TextBox",body,{Size=UDim2.new(1,0,0,34),BackgroundColor3=colors.panel,TextColor3=colors.text,PlaceholderText=text,Text="",TextSize=15,Font=Enum.Font.Gotham,ClearTextOnFocus=false})
 round(b);return b
end
local render
local function refresh()
 local v,err=request("snapshot")
 if v then data=v;render() else say(err) end
end
local function action(name,id,value,reason)
 local v,err=request(name,id,value,reason)
 say(v or err)
 if v then
  if selected and (name=="strike" or name=="removeStrike" or name=="reset" or name=="kick" or name=="ban24" or name=="ban7" or name=="permanent" or name=="unban" or name=="note" or name=="review") then
   local updated=request("history",selected)
   if updated then history=updated end
  end
  refresh()
 end
end
local function loadHistory(id)
 local v,err=request("history",id)
 if v then selected=id;history=v;render() else say(err) end
end
local function play(clip)
 stopReplay()
 local samples=clip.samples
 if #samples<2 then say("Not enough samples");return end
 local frame=create("ViewportFrame",body,{Size=UDim2.new(1,0,0,240),BackgroundColor3=colors.header})
 round(frame)
 local model=create("WorldModel",frame,{})
 local cam=create("Camera",frame,{})
 frame.CurrentCamera=cam
 local marker=create("Part",model,{Size=Vector3.new(2,3,1),Anchored=true,Color=colors.blue,CanCollide=false})
 local origin=Vector3.new(table.unpack(samples[1].p))
 local index=1
 local elapsed=0
 local angle=0
 button(body,"Change replay angle",function() angle+=math.pi/2 end)
 local function show()
  local s=samples[index]
  local pos=Vector3.new(table.unpack(s.p))-origin
  marker.CFrame=CFrame.new(pos)*CFrame.Angles(table.unpack(s.r))
  cam.CFrame=CFrame.lookAt(pos+Vector3.new(math.sin(angle)*20,12,math.cos(angle)*20),pos)
 end
 show()
 replayConnection=RunService.RenderStepped:Connect(function(dt)
  elapsed+=dt
  while index<#samples and samples[index+1].t-samples[1].t<=elapsed do index+=1 end
  if index==#samples and elapsed>samples[index].t-samples[1].t+1 then elapsed=0;index=1 end
  show()
 end)
end
local function clipButton(clip)
 button(body,clip.kind.." | "..clip.userId.." | "..clip.id,function()
  local v,err=request("evidence",clip.id,clip.userId)
  if v then
   clear();label(body,"Position reconstruction (not video)",32);button(body,"Back",render);play(v)
   for _,review in ipairs({"Confirmed","FalsePositive","NeedsReview"}) do
    button(body,"Review: "..review,function()
     local saved,err=request("review",clip.userId,clip.id,review)
     say(saved or err)
    end)
   end
  else say(err) end
 end)
end
local function rows(entries,formatter)
 for i=#entries,1,-1 do label(body,formatter(entries[i]),30) end
end
render=function()
 clear()
 label(body,page,34).TextSize=20
 button(body,"Refresh",refresh)
 if page=="Overview" then
  label(body,"Players: "..#data.players.."   |   Detections: "..data.total)
  label(body,"Session kicks: "..data.kicks.."   |   Session bans: "..data.bans)
  local total,known=0,0
  for _,v in ipairs(data.players) do if v.strikes~=nil then total+=v.strikes;known+=1 end end
  label(body,"Active strike weight: "..total.." (loaded profiles "..known.."/"..#data.players..")")
  label(body,"Engine: "..(data.enabled and "Monitoring" or "Disabled").."   |   Pending writes: "..data.pending.."   |   Dropped: "..data.dropped)
  for _,v in ipairs(data.players) do
   if v.risk>0 then
    label(body,v.name.." | Risk "..v.risk.."/100")
    local bar=create("Frame",body,{Size=UDim2.new(1,0,0,8),BackgroundColor3=colors.panel});round(bar,4)
    local fill=create("Frame",bar,{Size=UDim2.fromScale(v.risk/100,1),BackgroundColor3=colors.blue});round(fill,4)
   end
  end
  rows(data.incidents,function(v) return v.name.." | "..v.kind.." | "..math.floor(v.risk) end)
 elseif page=="Players" then
  local search=input("Filter username or UserId")
  local list=create("Frame",body,{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1})
  local function rebuild()
   list:ClearAllChildren();create("UIListLayout",list,{Padding=UDim.new(0,4)})
   local q=string.lower(search.Text)
   for _,v in ipairs(data.players) do
    if q=="" or string.find(string.lower(v.name),q,1,true) or string.find(tostring(v.id),q,1,true) then
     button(list,v.name.." | "..v.id.." | "..v.age.."d | "..v.ping.."ms | Strikes "..tostring(v.strikes or "?").." | Risk "..v.risk,function() loadHistory(v.id) end)
    end
   end
  end
  search:GetPropertyChangedSignal("Text"):Connect(rebuild);rebuild()
  if selected and history then
   label(body,"Selected: "..selected.." | Strikes: "..history.total.." | "..history.recommendation)
   button(body,"Spectate selected",function()
    local id,err=request("spectate",selected)
    local target=id and Players:GetPlayerByUserId(id)
    local hum=target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
    if hum then workspace.CurrentCamera.CameraSubject=hum else say(err or "Unavailable") end
   end)
   button(body,"Stop spectating",function()
    local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if hum then workspace.CurrentCamera.CameraSubject=hum end
   end)
   local note=input("Moderator note (max 160 bytes)")
   button(body,"Save note",function() action("note",selected,note.Text) end)
   rows(history.audit,function(v) return v.action.." | "..(v.note or v.reason or "") end)
   rows(history.history,function(v) return v.kind.." | "..os.date("!%Y-%m-%d %H:%M",v.time) end)
  end
 elseif page=="Detections" then
  for name,enabled in pairs(data.detections) do
   button(body,name..": "..(enabled and "ON" or "OFF"),function() action("setting",name,not enabled) end)
  end
 elseif page=="Evidence & Replay" then
  label(body,"Server-side movement reconstruction")
  for _,clip in ipairs(data.clips) do clipButton(clip) end
  if history then for _,clip in ipairs(history.clips) do clipButton(clip) end end
 elseif page=="Strike Management" or page=="Ban Management" then
  local idBox=input("Target UserId")
  if selected then idBox.Text=tostring(selected) end
  local reason="Cheating"
  local reasonButton
  local reasons={"Cheating","RemoteAbuse","RulesViolation","ReviewConfirmed"}
  local reasonIndex=1
  reasonButton=button(body,"Reason: "..reason,function()
   reasonIndex=reasonIndex%#reasons+1;reason=reasons[reasonIndex];reasonButton.Text="Reason: "..reason
  end)
  button(body,"Load history",function() loadHistory(tonumber(idBox.Text)) end)
  local function mod(name)
   local id=tonumber(idBox.Text)
   if not id then say("Enter a UserId");return end
   action(name,id,nil,reason)
  end
  if page=="Strike Management" then
   local weight=1
   local weightButton
   weightButton=button(body,"Weight: 1",function() weight=weight%3+1;weightButton.Text="Weight: "..weight end)
   button(body,"Add strike",function() action("strike",tonumber(idBox.Text),weight,reason) end)
   button(body,"Reset strikes",function() mod("reset") end)
   if history then
    label(body,"Active strikes: "..history.total.." | Recommended: "..history.recommendation)
    for _,s in ipairs(history.strikes) do
     label(body,s.reason.." | Weight "..s.weight.." | "..s.id.." | "..(s.removed and "Removed" or os.date("!%Y-%m-%d",s.expires)))
     if not s.removed then button(body,"Remove strike "..string.sub(s.id,1,8),function() action("removeStrike",selected,s.id,reason) end) end
    end
   end
  else
   button(body,"Load native ban history",function()
    local list,err=request("banHistory",tonumber(idBox.Text))
    if list then clear();label(body,"Native ban history (first page)");button(body,"Back",render);for _,entry in ipairs(list) do label(body,entry,34) end else say(err) end
   end)
   for _,entry in ipairs({{"Kick","kick"},{"Ban 24 hours","ban24"},{"Ban 7 days","ban7"},{"Permanent ban","permanent"},{"Unban","unban"}}) do
    local armedId,armedReason,armedUntil
    local b
    b=button(body,entry[1],function()
     local id=tonumber(idBox.Text)
     if not id then say("Enter a UserId");return end
     if armedId~=id or armedReason~=reason or os.clock()>(armedUntil or 0) then
      armedId=id;armedReason=reason;armedUntil=os.clock()+5;b.Text="Confirm "..entry[1].." ("..id..")";return
     end
     armedId=nil;b.Text=entry[1];action(entry[2],id,nil,reason)
    end)
   end
   if history then rows(history.audit,function(v) return v.action.." | "..(v.phase or "").." | "..v.reason end) end
  end
 elseif page=="Webhooks" then
  label(body,"Configured channels: "..table.concat(data.webhook.enabled,", "))
  label(body,"Queued: "..data.webhook.queued.." | Dropped: "..data.webhook.dropped)
  button(body,"Queue test webhook",function() action("webhookTest") end)
  rows(data.webhook.logs,function(v) return v.kind.." | HTTP "..v.status.." | "..(v.success and "Delivered" or "Failed") end)
 elseif page=="Settings" then
  label(body,"Persistent configuration: "..data.configStatus.." | revision "..data.configRevision)
  button(body,"Global anti-cheat: "..(data.enabled and "ON" or "OFF"),function() action("setting","Global",not data.enabled) end)
  label(body,"Punishment mode: "..data.punishmentMode.." | Automatic temporary bans: "..tostring(data.autoTempBan))
  label(body,"Automatic permanent bans are disabled. Review evidence manually.")
 elseif page=="Audit Logs" then
  rows(data.audit,function(v) return v.action.." | actor "..v.actor.." | "..(v.reason or "") end)
 end
end
for _,name in ipairs({"Overview","Players","Detections","Evidence & Replay","Strike Management","Ban Management","Webhooks","Settings","Audit Logs"}) do
 local b=button(tabs,name,function() page=name;render() end,0)
 b.Size=UDim2.fromOffset(math.max(82,#name*8+16),32)
end
local visible=true
toggle=function()
 visible=not visible
 if visible then
  main.Visible=true;main.Size=UDim2.fromScale(.83,.78)
  TweenService:Create(main,TweenInfo.new(.16),{Size=UDim2.fromScale(.85,.82)}):Play()
 else
  stopReplay();main.Visible=false
 end
end
local reopen=button(gui,"AntiHack",function() if not visible then toggle() end end,0)
reopen.Size=UDim2.fromOffset(100,32);reopen.Position=UDim2.new(0,12,1,-44)
UIS.InputBegan:Connect(function(key,processed) if not processed and key.KeyCode==Enum.KeyCode.RightShift then toggle() end end)
render()


-- Refresh the overview without interrupting searches, moderation forms or replay.
task.spawn(function()
 while gui.Parent do
  task.wait(5)
  if visible and page=="Overview" and not busy then refresh() end
 end
end)
