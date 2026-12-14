-- Heuristic only: never sufficient for automatic bans.
return {name="Velocity",severity=3,confidence=0.45,check=function(ctx)
 return ctx.velocity.Magnitude > ctx.config.MaxVelocity
end}
