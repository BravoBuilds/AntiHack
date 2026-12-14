local Players=game:GetService("Players")
local M={}
function M.apply(id,duration,reason)
 if not Players.BanningEnabled then return false,"Enable Players.BanningEnabled in Studio" end
 local ok=pcall(function()
  Players:BanAsync({UserIds={id},Duration=duration,ApplyToUniverse=true,ExcludeAltAccounts=true,ApplyDeviceBlock=false,DisplayReason="Violation of experience rules. Contact the experience moderator to appeal.",PrivateReason=reason})
 end)
 return ok,ok and "Ban applied" or "Ban API failed"
end
function M.remove(id)
 if not Players.BanningEnabled then return false,"Banning disabled" end
 local ok=pcall(function() Players:UnbanAsync({UserIds={id},ApplyToUniverse=true}) end)
 return ok,ok and "Unbanned" or "Unban API failed"
end
return M

