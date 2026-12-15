local Tool = script.Parent

enabled = true




function onActivated()
	if not enabled  then
		return
	end

	enabled = false
	Tool.GripForward = Vector3.new(0,-.759,-.651)
	Tool.GripPos = Vector3.new(1.5,-.5,.3)
	Tool.GripRight = Vector3.new(1,0,0)
	Tool.GripUp = Vector3.new(0,.651,-.759)

	


	local sound = Tool.Handle.DrinkSound
	local h = Tool.Parent:FindFirstChild("Humanoid")

	if (h ~= nil) then
		sound.Parent = Tool.Parent
		sound:Play()
		if (h.MaxHealth > h.Health + 50) then
			h.Health = h.Health + 50
		else	
			h.Health = h.MaxHealth
		end
		Tool.Parent.ScriptRunZ.kg.Value  -= 1
	end

	script.Parent:Destroy()
end


script.Parent.Activated:connect(onActivated)

