local ReplicatedStorage=game:GetService("ReplicatedStorage")
local StarterGui=game:GetService("StarterGui")
local notice=ReplicatedStorage:WaitForChild("AntiHack"):WaitForChild("Remotes"):WaitForChild("Notice")
notice.OnClientEvent:Connect(function(message)
 if type(message)~="string" or #message>200 then return end
 for _=1,3 do
  local ok=pcall(function() StarterGui:SetCore("SendNotification",{Title="AntiHack",Text=message,Duration=8}) end)
  if ok then return end
  task.wait(1)
 end
end)
