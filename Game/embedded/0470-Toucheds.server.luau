local attac = true
function onTouched(hit)
	local human = hit.Parent:FindFirstChild("Humanoid") 
	
	if (human ~= nil and game.Players:FindFirstChild(hit.Parent.Name) == nil) and attac == true then
		human.Health -= 1
		attac = true
	end
end

if (script.Parent ~= nil) and (script.Parent.className == "Part") then --Work if in a block
	connection = script.Parent.Touched:connect(onTouched)
end