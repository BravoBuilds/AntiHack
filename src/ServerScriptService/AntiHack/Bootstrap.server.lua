local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local root=script.Parent
local C=require(root.Config.Settings)
local E=require(root.Core.Engine)
local P=require(root.Security.Permissions)
local A=require(root.Services.Admin)
local W=require(root.Services.Webhooks)
local D=require(root.Services.DataStore)
local ConfigService=require(root.Services.Configuration)
local Policy=require(root.Services.Policy)
local shared=ReplicatedStorage:WaitForChild("AntiHack")
local protocol=require(shared.Shared.Protocol)
local folder=shared:FindFirstChild(protocol.Folder)
if not folder then folder=Instance.new("Folder");folder.Name=protocol.Folder;folder.Parent=shared end
assert(folder:IsA("Folder"),"Invalid AntiHack remotes folder")
local remote=folder:FindFirstChild(protocol.Request)
if not remote then remote=Instance.new("RemoteFunction");remote.Name=protocol.Request;remote.Parent=folder end
assert(remote:IsA("RemoteFunction"),"Invalid AntiHack admin remote")
A.bind(remote)
local notice=folder:FindFirstChild("Notice")
if not notice then notice=Instance.new("RemoteEvent");notice.Name="Notice";notice.Parent=folder end
assert(notice:IsA("RemoteEvent"),"Invalid notice remote")
Policy.start(notice)
E.start()
W.start()
ConfigService.start()
D.start()
local function join(p)
 E.join(p)
 D.track(p.UserId)
 task.spawn(P.load,p)
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p) E.leave(p);P.remove(p);D.untrack(p.UserId) end)
for _,p in ipairs(Players:GetPlayers()) do join(p) end
local elapsed=0
RunService.Heartbeat:Connect(function(dt)
 elapsed+=dt
 if elapsed<C.SampleInterval then return end
 local interval=elapsed
 elapsed=0
 for _,p in ipairs(Players:GetPlayers()) do
  local ok=pcall(E.sample,p,interval)
  if not ok then E.exempt(p,1) end
 end
end)
W.enqueue("Lifecycle",{State="Started"},1)
print("[AntiHack] monitoring initialized")

