local model = script.Parent
local Centre = script.Parent.PrimaryPart
function move()
	if model.Open.Value == false and model.Moving.Value == false then
		print("triggered")
		model.Open.Value = true
		model.Moving.Value = true
		for i = 1,70 do
			model:SetPrimaryPartCFrame(Centre.CFrame * CFrame.Angles(math.rad(1), 0, 0))
			wait(0.01)
		end
		model.Moving.Value = false
	elseif model.Open.Value == true and model.Moving.Value == false then
		model.Moving.Value = true
		for i = 1,70 do
		model:SetPrimaryPartCFrame(Centre.CFrame * CFrame.Angles(math.rad(-1), 0, 0))
		wait(0.01)
		end	
		model.Open.Value = false
		model.Moving.Value = false
	else
		
	end
end

function trigger(m) 
  model.Trigger.Value = true
  move()
  model.Trigger.Value = false
 end


script.Parent.Parent.Button.ClickDetector.MouseClick:connect(trigger)
