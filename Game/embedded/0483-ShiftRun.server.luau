script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr, getvar)
	if getvar == true then
		script.Parent.ScriptRunZ.speed.Value = 26
		script.Parent.ScriptRunZ.view.Value = 80
		script.Parent.ScriptRunZ.Script.run.Value = true
	elseif getvar == false then
		script.Parent.ScriptRunZ.Script.run.Value = false
	end
end)