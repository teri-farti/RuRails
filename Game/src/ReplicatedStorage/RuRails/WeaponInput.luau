local WeaponInput = {}
function WeaponInput.Bind(tool, mouse, down, up, reload)
	local signal=Instance.new("BindableEvent");signal.Name="RR_Reload";signal.Parent=tool
	local connections={tool.Activated:Connect(down),tool.Deactivated:Connect(up),signal.Event:Connect(reload)}
	if mouse then mouse.Icon="rbxassetid://18662154" end
	local cleaned=false
	return function()
		if cleaned then return end;cleaned=true
		up()
		for _, connection in connections do connection:Disconnect() end
		signal:Destroy()
	end
end
return WeaponInput
