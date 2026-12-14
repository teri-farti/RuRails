local attac = true
local nomalAnimation = script.Parent.Parent.Humanoid:LoadAnimation(script.Parent.Parent.Animations.AttackIdleAnimation)
nomalAnimation.Looped = false
nomalAnimation.Priority = Enum.AnimationPriority.Action
local attackAnimation = script.Parent.Parent.Humanoid:LoadAnimation(script.Parent.Parent.Animations.AttackAnimation)
attackAnimation.Looped = false
attackAnimation.Priority = Enum.AnimationPriority.Action
nomalAnimation:Play()
script.Parent.Touched:connect(function(hit)
	local human = hit.Parent:findFirstChild("Humanoid")
	if (human ~= nil and game.Players:FindFirstChild(hit.Parent.Name) ~= nil) and attac == true then
		attac = false
		nomalAnimation:Stop()
		human.Health = human.Health - 20
		attackAnimation:Play()
		script.Parent.SwordSlash:Play()
		wait(2)
		nomalAnimation:Play()
		attac = true
	end
end)