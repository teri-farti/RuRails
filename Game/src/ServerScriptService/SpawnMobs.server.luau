local num = 3
while wait(0.1) do
	if game.Lighting.ClockTime >= 6 and game.Lighting.ClockTime <= 9 then
		local list = game.Workspace:children()
		for x = 1, #list do
			temp2 = list[x]
			if game.Players:FindFirstChild(temp2.Name) ~= nil then
				for i = 0,num,1 do
					local npc = game.ReplicatedStorage.Models.Persons.Grandma:Clone()
					npc.Parent = workspace.Models.NPC
					npc:FindFirstChild("HumanoidRootPart").CFrame = npc:FindFirstChild("HumanoidRootPart").CFrame + Vector3.new(math.random(-500,500),0,math.random(-500,500))
					wait(600/num)
				end
			end
		end
		num += math.random(2,3)
	end


	if game.Lighting.ClockTime >= 20  and game.Lighting.ClockTime <= 24 or game.Lighting.ClockTime >= 0  and game.Lighting.ClockTime <= 6 then
		local list = game.Workspace:children()
		for x = 1, #list do
			temp2 = list[x]
			if game.Players:FindFirstChild(temp2.Name) ~= nil then
				for i = 0,num,1 do
					local npc = nil
					if math.random(1,2) == 1 then
						npc = game.ReplicatedStorage.Models.Persons.Gopota:Clone()
					else
						npc = game.ReplicatedStorage.Models.Persons.Homeless:Clone()
					end
					npc.Parent = workspace.Models.NPC
					npc:FindFirstChild("HumanoidRootPart").CFrame = npc:FindFirstChild("HumanoidRootPart").CFrame + Vector3.new(math.random(-50,50),0,math.random(-50,50))
					wait(600/num)
				end
			end
		end
		num += math.random(2,3)
	end
end