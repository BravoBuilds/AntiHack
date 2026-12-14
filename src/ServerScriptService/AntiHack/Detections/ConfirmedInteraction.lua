-- Event-driven: accept evidence only from the game's server-authoritative integration.
return {name="ConfirmedInteraction",kind="event",severity=4,confidence=1,check=function(ctx)
 return ctx.serverVerified==true and ctx.category=="Interaction"
end}
