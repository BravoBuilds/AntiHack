local C=require(script.Parent.Parent.Config.Settings)
local U=require(script.Parent.Parent.Core.Util)
local M={clips={}}
function M.sample(session,root,humanoid)
 local position=root.Position
 local velocity=root.AssemblyLinearVelocity
 if not U.vector(position) or not U.vector(velocity) then return end
 local rx,ry,rz=root.CFrame:ToOrientation()
 local sample={t=os.clock(),p={position.X,position.Y,position.Z},v={velocity.X,velocity.Y,velocity.Z},r={rx,ry,rz},state=humanoid:GetState().Name}
 U.push(session.buffer,sample,math.ceil(C.EvidenceBefore/C.SampleInterval)+1)
 if session.capture then
  U.push(session.capture.samples,sample,math.ceil((C.EvidenceBefore+C.EvidenceAfter)/C.SampleInterval)+4)
 end
end
function M.begin(session,incident)
 if session.capture then return end
 session.capture={id=incident.id,userId=incident.userId,time=incident.time,kind=incident.kind,samples=table.clone(session.buffer),deadline=os.clock()+C.EvidenceAfter,jobId=game.JobId,placeId=game.PlaceId}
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

