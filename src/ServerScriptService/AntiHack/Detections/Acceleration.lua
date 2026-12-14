-- Heuristic only: never sufficient for automatic bans.
return {name="Acceleration",severity=2,confidence=0.4,check=function(ctx)
 return ctx.acceleration > ctx.config.MaxAcceleration
end}
