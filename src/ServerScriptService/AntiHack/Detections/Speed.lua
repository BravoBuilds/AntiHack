-- Heuristic only: never sufficient for automatic bans.
return {name="Speed",severity=3,confidence=0.65,check=function(ctx)
 return ctx.horizontal > ctx.config.MaxWalkSpeed + ctx.config.SpeedSlack + ctx.ping*25
end}
