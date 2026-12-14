local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CameraEvent = ReplicatedStorage:WaitForChild("CameraEvent")
local GameOverEvent = ReplicatedStorage:WaitForChild("GameOverEvent")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- ⚡ Камера на труп
CameraEvent.OnClientEvent:Connect(function(part)
	if part and part:IsA("BasePart") then
		cam.CameraSubject = part
		cam.CameraType = Enum.CameraType.Custom
		player.CameraMode = Enum.CameraMode.Classic -- разрешаем отдаление
		player.CameraMaxZoomDistance = 10
	end
end)

-- ⚡ Game Over экран
GameOverEvent.OnClientEvent:Connect(function()
	-- создаём экран если его нет
	if not playerGui:FindFirstChild("GameOverUI") then
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "GameOverUI"
		screenGui.IgnoreGuiInset = true
		screenGui.ResetOnSpawn = false
		screenGui.Parent = playerGui

		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.BackgroundTransparency = 1 -- изначально прозрачный
		frame.Parent = screenGui

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 0.2, 0)
		label.Position = UDim2.new(0, 0, 0.4, 0)
		label.BackgroundTransparency = 1
		label.Text = "GAME OVER"
		label.TextColor3 = Color3.new(1, 0, 0)
		label.TextScaled = true
		label.Font = Enum.Font.Arcade
		label.TextTransparency = 1 -- плавное появление
		label.Parent = frame

		-- анимация затемнения
		local tweenService = game:GetService("TweenService")
		local fade = tweenService:Create(frame, TweenInfo.new(2), {BackgroundTransparency = 0.3})
		local textFade = tweenService:Create(label, TweenInfo.new(2), {TextTransparency = 0})
		fade:Play()
		textFade:Play()
	end
end)
