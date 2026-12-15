local Players=game:GetService("Players")
local messages={
	"Найди канистру. E — поднять предмет. Зажми мышь или кнопку Drag, чтобы перетаскивать мебель.",
	"Топливо можно получить из мусора. Найди переработчик на стартовой станции, в городе или на заправке.",
	"Перетащи стул, батарею, маленький/старый стол или граммофон во вход переработчика. Отпусти предмет внутри — из выхода появится канистра.",
	"Забери канистру из выхода. Если поднял её через E, нажми Backspace / Del, затем перетащи к топливному входу поезда.",
	"Поезд заправлен! Вперёд — разгон, назад — тормоз. Z закрепляет груз. Shift — бег. Нажми «Завершить обучение».",
}
local function added(player)
	if player:GetAttribute("RR_TutorialComplete") then return end
	player:SetAttribute("RR_TutorialStage",player:GetAttribute("RR_TutorialStage") or 1)
	local gui=game.ReplicatedStorage.GUI:WaitForChild("Education"):Clone()
	gui.ResetOnSpawn=false
	gui.DisplayOrder=220
	local playerGui=player:WaitForChild("PlayerGui")
	local previous=playerGui:FindFirstChild("Education")
	if previous then previous:Destroy() end
	local label=gui:FindFirstChild("Text",true)
	local nextButton=Instance.new("TextButton")
	nextButton.Name="NextTip"; nextButton.Size=UDim2.fromOffset(260,42)
	nextButton.ZIndex=10
	nextButton.AnchorPoint=Vector2.new(0.5,1); nextButton.Position=UDim2.new(0.5,0,1,-24)
	local panel=game.StarterGui:FindFirstChild("Button")
	local style=panel and panel:FindFirstChild("E",true)
	nextButton.BackgroundColor3=style and style.BackgroundColor3 or Color3.fromRGB(0,200,255)
	nextButton.TextColor3=style and style.TextColor3 or Color3.new(0,0,0)
	nextButton.Font=style and style.Font or Enum.Font.Arcade;nextButton.TextSize=18
	if style then
		for _,effect in style:GetChildren() do
			if effect:IsA("UIGradient") or effect:IsA("UICorner") or effect:IsA("UIStroke") then effect:Clone().Parent=nextButton end
		end
	end
	nextButton:SetAttribute("RR_TutorialButton",true)
	nextButton.Parent=gui
	local changed
	local function update()
		local stage=player:GetAttribute("RR_TutorialStage") or 1
		if stage>=6 then
			player:SetAttribute("RR_TutorialComplete",true);gui:Destroy()
			if changed then changed:Disconnect() end
			return
		end
		if label then label.Text=messages[stage] end
		nextButton.Text=if stage==5 then "Завершить обучение [N]" else "Следующая подсказка [N]"
	end
	changed=player:GetAttributeChangedSignal("RR_TutorialStage"):Connect(update)
	gui.Destroying:Once(function() if changed then changed:Disconnect() end end)
	update()
	gui.Parent=playerGui
end
Players.PlayerAdded:Connect(added)
for _, player in Players:GetPlayers() do task.spawn(added,player) end
