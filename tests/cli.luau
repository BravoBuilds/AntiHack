--!strict
-- Pure modules only: Roblox engine-dependent integration tests belong in Studio.
local U=require("../src/ServerScriptService/AntiHack/Core/Util")
local R=require("../src/ServerScriptService/AntiHack/Core/Risk")
local L=require("../src/ServerScriptService/AntiHack/Security/RateLimiter")
assert(U.userId(42))
assert(not U.userId(-1) and not U.userId(0) and not U.userId(1.5))
assert(not U.userId(0/0) and not U.userId(math.huge) and not U.userId("42"))
assert(R.decay(2,100,1)==0 and R.decay(50,5,2)==40)
assert(R.add(99,5,1,3,0)==100)
assert(R.add(0,4,.8,1,.2)<R.add(0,4,.8,1,0))
local buckets: {[any]: L.Bucket}={}
assert(L.allow(buckets,"a",0,1,2))
assert(L.allow(buckets,"a",0,1,2))
assert(not L.allow(buckets,"a",0,1,2))
assert(L.allow(buckets,"b",0,1,2))
assert(L.allow(buckets,"a",1,1,2))
assert(not L.allow(buckets,"a",1,1,2))
local list: {any}={}
for i=1,10 do U.push(list,i,3) end
assert(#list==3 and list[1]==8 and list[3]==10)
print("Pure Luau assertions passed")
