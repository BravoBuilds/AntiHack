-- Run in a Studio server test script after installing AntiHack.
local root=game:GetService("ServerScriptService"):WaitForChild("AntiHack")
local U=require(root.Core.Util)
local R=require(root.Core.Risk)
local L=require(root.Security.RateLimiter)
assert(U.userId(123) and not U.userId(-1) and not U.userId(0/0) and not U.userId(math.huge))
assert(not U.userId(1.5))
assert(R.decay(2,100,1)==0 and R.add(99,5,1,3,0)==100)
local buckets={}
assert(L.allow(buckets,"a",0,1,2))
assert(L.allow(buckets,"a",0,1,2))
assert(not L.allow(buckets,"a",0,1,2))
assert(L.allow(buckets,"a",1,1,2))
local list={}
for i=1,10 do U.push(list,i,3) end
assert(#list==3 and list[1]==8)
print("AntiHack unit assertions passed")
return true

