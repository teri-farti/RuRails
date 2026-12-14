local larm = script.Parent:FindFirstChild("HumanoidRootPart")
local rarm = script.Parent:FindFirstChild("HumanoidRootPart")
local per = script.Parent
local SimplePath = require(game:GetService("ServerStorage").SimplePath)
local parth = SimplePath.new(per)

function findNearestTorso(pos)
	local list = game.Workspace:children()
	local torso = nil
	local dist = 100
	local temp = nil
	local human = nil
	local temp2 = nil
	for x = 1, #list do
		temp2 = list[x]
		if (temp2.className == "Model") and (temp2 ~= script.Parent) then
			temp = temp2:findFirstChild("HumanoidRootPart")
			human = temp2:findFirstChild("Humanoid")
			if (temp ~= nil) and (human ~= nil) and (human.Health - 15) then
				if (temp.Position - pos).magnitude < dist and game.Players:FindFirstChild(temp2.Name) ~= nil  then
					torso = temp
					dist = (temp.Position - pos).magnitude
				end
			end
		end
	end
	return torso
end




while true do
	wait(0)
	local target = findNearestTorso(script.Parent.HumanoidRootPart.Position)
	if target ~= nil then
		parth:Run(target)
	else
		parth:Run(script.Parent.HumanoidRootPart.Position + Vector3.new(math.random(-35,35),0,math.random(-35,35)))
		wait(math.random(3,5))
	end

end
