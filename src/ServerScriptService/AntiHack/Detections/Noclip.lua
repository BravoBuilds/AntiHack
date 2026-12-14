-- Heuristic only: never sufficient for automatic bans.
return {name="Noclip",severity=3,confidence=0.4,check=function(ctx)
 if ctx.distance < 3 or ctx.distance > 40 then return false end
 local hit=workspace:Raycast(ctx.previousPosition,ctx.position-ctx.previousPosition,ctx.raycast)
 return hit~=nil and hit.Distance < ctx.distance-2
end}
