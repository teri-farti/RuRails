local Tool = script.Parent
local TweenService = game:GetService("TweenService")
local camera = game.Workspace.CurrentCamera
local h = Tool:FindFirstChild("Humanoid")
if (h ~= nil) then
	while wait(0.1) do
		if game.MarketplaceService:UserOwnsGamePassAsync(game.Players:FindFirstChild(Tool.Name).UserId, 1118101134) then
			TweenService:Create(h, TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {WalkSpeed = script.speed.Value - script.kg.Value / 2}):Play()
			TweenService:Create(camera, TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {FieldOfView = script.view.Value - script.kg.Value / 2}):Play()
		else
			TweenService:Create(h, TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {WalkSpeed = script.speed.Value - script.kg.Value}):Play()
			TweenService:Create(camera, TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {FieldOfView = script.view.Value - script.kg.Value}):Play()
		end
	end
end
