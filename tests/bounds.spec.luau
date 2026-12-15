local Bounds=require("../Game/src/ReplicatedStorage/RuRails/Bounds")
local function box(x,z,hx,hz,angle)
	local c,s=math.cos(angle or 0),math.sin(angle or 0)
	return {x=x,z=z,hx=hx,hz=hz,ax=c,az=s,bx=-s,bz=c}
end
local rail=box(-100000,0,1022.5,5)
assert(Bounds.overlap(rail,box(-100000,3,10,10)),"Building over rails must be rejected")
assert(Bounds.overlap(rail,box(-100000,20,10,10),12),"Rail safety corridor must be reserved")
assert(not Bounds.overlap(rail,box(-100000,40,10,10),12),"Safe roadside position must remain available")
assert(Bounds.overlap(rail,box(-100000,25,40,2,math.pi/4),12),"Rotated building corner must be tested, not just its center")
math.randomseed(426)
for _=1,2000 do
	local a=box(math.random(-100,100),math.random(-100,100),math.random(1,40),math.random(1,40),math.random()*math.pi)
	local b=box(math.random(-100,100),math.random(-100,100),math.random(1,40),math.random(1,40),math.random()*math.pi)
	assert(Bounds.overlap(a,b,3)==Bounds.overlap(b,a,3),"Overlap must be symmetric")
	local old=Bounds.overlap(a,b,3)
	a.x-=100000;b.x-=100000;a.z+=430;b.z+=430
	assert(Bounds.overlap(a,b,3)==old,"World translation must not change placement")
	b.x+=10000
	assert(not Bounds.overlap(a,b,3),"Separated boxes must not overlap")
end
print("PASS: rail clearance, rotated footprints, 6000 symmetry/translation/separation checks")
