local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		-- как только игрок появился — сразу убираем все ForceField
		character.ChildAdded:Connect(function(child)
			if child:IsA("ForceField") then
				child:Destroy()
			end
		end)

		-- если вдруг уже появился
		local ff = character:FindFirstChildOfClass("ForceField")
		if ff then ff:Destroy() end
	end)
end)