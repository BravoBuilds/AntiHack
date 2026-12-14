--!strict
local Limiter = {}
export type Bucket = {tokens:number, last:number}
function Limiter.allow(buckets: {[any]: Bucket}, key: any, now: number, rate: number, burst: number): boolean
 local bucket = buckets[key]
 if not bucket then bucket={tokens=burst,last=now}; buckets[key]=bucket end
 bucket.tokens=math.min(burst,bucket.tokens+math.max(0,now-bucket.last)*rate)
 bucket.last=now
 if bucket.tokens<1 then return false end
 bucket.tokens-=1
 return true
end
return Limiter

