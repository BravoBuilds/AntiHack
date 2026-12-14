-- Heuristic only: never sufficient for automatic bans.
return {name="Fly",severity=3,confidence=0.45,check=function(ctx)
 return ctx.air > ctx.config.MaxAirSeconds and math.abs(ctx.velocity.Y)<8
end}
