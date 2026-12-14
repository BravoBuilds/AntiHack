--!strict
local Util = {}
function Util.finite(n: any): boolean
 return type(n) == "number" and n == n and math.abs(n) < math.huge
end
function Util.userId(n: any): boolean
 return Util.finite(n) and n > 0 and n % 1 == 0 and n < 2^53
end
function Util.vector(v: any): boolean
 return typeof(v) == "Vector3" and Util.finite(v.X) and Util.finite(v.Y) and Util.finite(v.Z)
end
function Util.push(list: {any}, item: any, limit: number)
 table.insert(list,item)
 while #list > limit do table.remove(list,1) end
end
function Util.copy(list: {any}): {any}
 return table.clone(list)
end
return Util

