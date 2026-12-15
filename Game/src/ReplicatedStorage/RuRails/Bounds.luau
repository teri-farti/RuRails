-- Horizontal oriented rectangles. All four separating axes are checked.
local Bounds = {}
function Bounds.overlap(a,b,margin)
	margin=margin or 0
	local dx,dz=b.x-a.x,b.z-a.z
	for _, axis in {{a.ax,a.az},{a.bx,a.bz},{b.ax,b.az},{b.bx,b.bz}} do
		local x,z=axis[1],axis[2]
		local distance=math.abs(dx*x+dz*z)
		local ra=a.hx*math.abs(a.ax*x+a.az*z)+a.hz*math.abs(a.bx*x+a.bz*z)
		local rb=b.hx*math.abs(b.ax*x+b.az*z)+b.hz*math.abs(b.bx*x+b.bz*z)
		if distance>ra+rb+margin then return false end
	end
	return true
end
return Bounds
