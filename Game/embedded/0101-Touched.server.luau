function onTouched(hit)
	local human = hit.Parent:FindFirstChild("Humanoid") 
        
	if (human ~= nil) then
		human.Health -= 5
	end
end

if (script.Parent ~= nil) and (script.Parent.className == "Part") then --Work if in a block
	connection = script.Parent.Touched:connect(onTouched)
end