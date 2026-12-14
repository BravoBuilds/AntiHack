-- Heuristic only: never sufficient for automatic bans.
return {name="InfiniteJump",severity=2,confidence=0.4,check=function(ctx)
 return ctx.airJumps > ctx.config.MaxAirJumps
end}
