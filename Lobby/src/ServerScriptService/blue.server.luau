game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local hrp = character:WaitForChild("HumanoidRootPart")

		-- создаём эмиттер дыма
		-- создаём звук
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://14006215368" -- пример (мрачный бум)
		sound.Volume = 0.5
		sound.PlayOnRemove = true
		sound.Parent = hrp
		sound:Play()
		-- проигрываем звук и сразу удаляем (чтобы отработал PlayOnRemove)
		
		-- убираем дым через 2 секунды
		task.delay(1, function()
			
		end)
	end)
end)