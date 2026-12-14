local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local M={clips={}}
function M.sample(session,root,humanoid)
 local position=root.Position
 local velocity=root.AssemblyLinearVelocity
 if not U.vector(position) or not U.vector(velocity) then return end
 local rx,ry,rz=root.CFrame:ToOrientation()
 if not U.finite(rx) or not U.finite(ry) or not U.finite(rz) then return end
 local sample={t=os.clock(),p={position.X,position.Y,position.Z},v={velocity.X,velocity.Y,velocity.Z},r={rx,ry,rz},state=humanoid:GetState().Name}
 U.push(session.buffer,sample,math.ceil(C.EvidenceBefore/C.SampleInterval)+1)
 if session.capture then
  U.push(session.capture.samples,sample,math.ceil((C.EvidenceBefore+C.EvidenceAfter)/C.SampleInterval)+4)
 end
end
function M.begin(session,incident)
 if not session.capture then
  session.capture={id=incident.id,userId=incident.userId,time=incident.time,kind=incident.kind,samples=table.clone(session.buffer),markers={},deadline=os.clock()+C.EvidenceAfter,jobId=game.JobId,placeId=game.PlaceId}
 end
 U.push(session.capture.markers,{id=incident.id,kind=incident.kind,t=os.clock()},24)
 return session.capture.id
end
function M.finish(session)
 local clip=session.capture
 if not clip then return nil end
 session.capture=nil
 clip.deadline=nil
 U.push(M.clips,clip,C.MaxClips)
 return clip
end
function M.find(id)
 for _,clip in ipairs(M.clips) do if clip.id==id then return clip end end
end
return M

