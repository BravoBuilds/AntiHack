-- Heuristic only: never sufficient for automatic bans.
return {name="Teleport",severity=4,confidence=0.7,check=function(ctx)
 return ctx.distance > ctx.config.TeleportDistance + ctx.ping*100
end}
