local attac = true
local attackAnimation = script.Parent.Parent.Humanoid:LoadAnimation(script.Parent.Parent.Animations.AttackAnimation)
attackAnimation.Looped = false
attackAnimation.Priority = Enum.AnimationPriority.Action
script.Parent.Touched:connect(function(hit)
	local human = hit.Parent:findFirstChild("Humanoid")
	if (human ~= nil and game.Players:FindFirstChild(hit.Parent.Name) ~= nil) and attac == true then
		attac = false
		human.Health = human.Health - 15
		attackAnimation:Play()
		script.Parent.SwordSlash:Play()
		wait(2)
		attac = true
	end
end)