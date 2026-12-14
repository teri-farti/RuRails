clon = script.tp:Clone()
clon.Parent = script.Parent
clon.Enabled = true
while wait(1) do
	if clon.Parent== nil then
		wait(5)
		clon = script.tp:Clone()
		clon.Parent = script.Parent
		clon.Enabled = true
	end
end