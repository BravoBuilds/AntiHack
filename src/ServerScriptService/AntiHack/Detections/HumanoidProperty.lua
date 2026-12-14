-- Heuristic only: never sufficient for automatic bans.
return {name="HumanoidProperty",severity=2,confidence=0.4,check=function(ctx)
 return ctx.humanoid.WalkSpeed > ctx.config.MaxWalkSpeed
end}
