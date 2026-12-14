--!strict
local Risk={}
function Risk.decay(value:number,dt:number,rate:number):number
 return math.clamp(value-math.max(0,dt)*rate,0,100)
end
function Risk.add(value:number,severity:number,confidence:number,independent:number,latency:number):number
 local reliability=math.clamp(1-latency,0.5,1)
 return math.clamp(value+severity*confidence*4*reliability+math.min(independent,4),0,100)
end
return Risk

