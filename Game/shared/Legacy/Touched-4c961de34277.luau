script.Parent.Touched:connect(function(hit) 
	if hit.Parent:FindFirstChild("Humanoid") then
		local newScript = script.PlayerDamageScript:Clone() 
		newScript.Parent = hit
		newScript.Disabled = false 
	end
end)