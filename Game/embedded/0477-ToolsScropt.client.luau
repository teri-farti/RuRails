local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera
local Event = script.Parent:WaitForChild("ToolsEvent")

local currentHighlightedPart = nil
local currentHighlight = nil
local isMouseDown = false
local capturedPointOnMouseDown = nil -- НОВАЯ ПЕРЕМЕННАЯ: Захватываем точку при нажатии ЛКМ

local RAYCAST_DISTANCE = 15
local RAYCAST_PARAMS = RaycastParams.new()
RAYCAST_PARAMS.FilterType = Enum.RaycastFilterType.Blacklist
RAYCAST_PARAMS.FilterDescendantsInstances = {LocalPlayer.Character} -- Исключаем персонажа игрока из рейкаста

---
--### Функция: `updateHighlight`
--Эта функция обновляет выделение объекта под курсором.
--Она будет вызвана при каждом перемещении мыши.
---
local function updateHighlight()
	-- Не обновляем выделение, если ЛКМ зажата и мы "захватили" объект.
	-- Выделение должно оставаться на захваченном объекте.
	if isMouseDown and capturedPointOnMouseDown then
		return
	end

	local mouseLocation = UserInputService:GetMouseLocation()
	local cameraRay = Camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
	local raycastResult = Workspace:Raycast(cameraRay.Origin, cameraRay.Direction * RAYCAST_DISTANCE, RAYCAST_PARAMS)

	local newHighlightedPart = nil
	if raycastResult and raycastResult.Instance then
		local instanceParent = raycastResult.Instance.Parent
		if instanceParent and (instanceParent:FindFirstChild("ThisTool") or instanceParent:FindFirstChild("ThisMebel")) then
			newHighlightedPart = raycastResult.Instance
		end
	end

	if newHighlightedPart ~= currentHighlightedPart then
		if currentHighlight then
			currentHighlight:Destroy()
			currentHighlight = nil
		end

		if newHighlightedPart then
			currentHighlight = Instance.new("Highlight")
			currentHighlight.FillTransparency = 1
			currentHighlight.Parent = newHighlightedPart
		end
		currentHighlightedPart = newHighlightedPart
	end
end

---
--### Обработка ввода пользователя
--Здесь мы подписываемся на события ввода, чтобы реагировать на действия игрока.
---
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end -- Игнорируем ввод, который уже был обработан Roblox

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		isMouseDown = true
		-- Захватываем currentHighlightedPart как объект для взаимодействия
		capturedPointOnMouseDown = currentHighlightedPart

		if capturedPointOnMouseDown and capturedPointOnMouseDown.Parent then
			if Workspace.Models.Terain.Train:FindFirstChild("TrainEnginecar") then
				if capturedPointOnMouseDown.Parent.Parent ~= Workspace.Models.Terain.Train.TrainEnginecar then
					-- Запускаем цикл отправки события, пока кнопка мыши удерживается
					while isMouseDown do
						local targetPosition = Camera.CFrame.Position + Camera.CFrame.LookVector * 5
						-- Отправляем capturedPointOnMouseDown, а не currentHighlightedPart
						Event:FireServer("XYZ", capturedPointOnMouseDown, targetPosition)
						task.wait(0) -- Используем task.wait вместо wait
					end
				end
			end
		end
	elseif input.UserInputType == Enum.UserInputType.Keyboard then
		-- Используем currentHighlightedPart для других действий (Z, E), так как они зависят от текущего наведения
		local parentOfHighlighted = currentHighlightedPart and currentHighlightedPart.Parent
		if not parentOfHighlighted then return end

		if input.KeyCode == Enum.KeyCode.Z then
			if currentHighlightedPart:FindFirstChild("Motor6D") == nil then
				local canPlaceOnTrain = false
				local placePosition = Mouse.Hit.Position -- Позиция по умолчанию - куда указывает курсор
				local mouseLocation = UserInputService:GetMouseLocation()
				local cameraRay = Camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
				local raycastResult = Workspace:Raycast(cameraRay.Origin, cameraRay.Direction * RAYCAST_DISTANCE, RAYCAST_PARAMS)
				if raycastResult and raycastResult.Instance.Parent and raycastResult.Instance.Parent == workspace.Models.Terain.Train.TrainEnginecar then
					canPlaceOnTrain = true
					-- Если цель - поезд, используем позицию, где произошло столкновение с поездом
					placePosition = raycastResult.Position
				end
				if canPlaceOnTrain then
					Event:FireServer("NotTrain", currentHighlightedPart)
				end
			else
				Event:FireServer("Train", currentHighlightedPart)
			end
		elseif input.KeyCode == Enum.KeyCode.E then
			local parentName = parentOfHighlighted.Name
			local isMebel = parentOfHighlighted:FindFirstChild("ThisMebel")

			if parentName == "AmmunitionAK47" then
				Event:FireServer("AmmunitionAK47", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionGun" then
				Event:FireServer("AmmunitionGun", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionMiniGun" then
				Event:FireServer("AmmunitionMiniGun", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionRocketLauncher" then
				Event:FireServer("AmmunitionRocketLauncher", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionShotGun" then
				Event:FireServer("AmmunitionShotGun", currentHighlightedPart, LocalPlayer)
			elseif parentName == "Bag" then
				Event:FireServer("Bag", currentHighlightedPart, LocalPlayer)
			elseif parentName == "HatRUS" then
				Event:FireServer("HatRUS", currentHighlightedPart, LocalPlayer)
			elseif parentName == "HatSSSR" then
				Event:FireServer("HatSSSR", currentHighlightedPart, LocalPlayer)
			elseif parentOfHighlighted:FindFirstChild("ThisTool") and game.ReplicatedStorage.Tools:FindFirstChild(parentName) then
				Event:FireServer("Tool", currentHighlightedPart, LocalPlayer)
			elseif isMebel then
				if isMebel.Value == false then
					Event:FireServer("false", currentHighlightedPart, LocalPlayer)
				else
					Event:FireServer("true", currentHighlightedPart, LocalPlayer)
				end
			end
		end
		
		LocalPlayer.PlayerGui.Button.E.Activated:Connect(function()
			local parentName = parentOfHighlighted.Name
			local isMebel = parentOfHighlighted:FindFirstChild("ThisMebel")

			if parentName == "AmmunitionAK47" then
				Event:FireServer("AmmunitionAK47", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionGun" then
				Event:FireServer("AmmunitionGun", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionMiniGun" then
				Event:FireServer("AmmunitionMiniGun", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionRocketLauncher" then
				Event:FireServer("AmmunitionRocketLauncher", currentHighlightedPart, LocalPlayer)
			elseif parentName == "AmmunitionShotGun" then
				Event:FireServer("AmmunitionShotGun", currentHighlightedPart, LocalPlayer)
			elseif parentName == "Bag" then
				Event:FireServer("Bag", currentHighlightedPart, LocalPlayer)
			elseif parentName == "HatRUS" then
				Event:FireServer("HatRUS", currentHighlightedPart, LocalPlayer)
			elseif parentName == "HatSSSR" then
				Event:FireServer("HatSSSR", currentHighlightedPart, LocalPlayer)
			elseif parentOfHighlighted:FindFirstChild("ThisTool") and game.ReplicatedStorage.Tools:FindFirstChild(parentName) then
				Event:FireServer("Tool", currentHighlightedPart, LocalPlayer)
			elseif isMebel then
				if isMebel.Value == false then
					Event:FireServer("false", currentHighlightedPart, LocalPlayer)
				else
					Event:FireServer("true", currentHighlightedPart, LocalPlayer)
				end
			end
		end) 
		
		LocalPlayer.PlayerGui.Button.Z.Activated:Connect(function()
			if currentHighlightedPart then
				if currentHighlightedPart:FindFirstChild("Motor6D") == nil then
					local canPlaceOnTrain = false
					local placePosition = Mouse.Hit.Position -- Позиция по умолчанию - куда указывает курсор
					local mouseLocation = UserInputService:GetMouseLocation()
					local cameraRay = Camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
					local raycastResult = Workspace:Raycast(cameraRay.Origin, cameraRay.Direction * RAYCAST_DISTANCE, RAYCAST_PARAMS)
					if raycastResult and raycastResult.Instance.Parent and raycastResult.Instance.Parent == workspace.Models.Terain.Train.TrainEnginecar then
						canPlaceOnTrain = true
						-- Если цель - поезд, используем позицию, где произошло столкновение с поездом
						placePosition = raycastResult.Position
					end
					if canPlaceOnTrain then
						Event:FireServer("NotTrain", currentHighlightedPart)
					end
				else
					Event:FireServer("Train", currentHighlightedPart)
				end
			end
		end)
	end

end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		isMouseDown = false
		-- Отправляем capturedPointOnMouseDown для события "non"
		if capturedPointOnMouseDown then
			Event:FireServer("non", capturedPointOnMouseDown)
		end
		capturedPointOnMouseDown = nil -- Сбрасываем захваченную точку
	end
end)

---
--### Отслеживание движения мыши
--Этот обработчик будет вызывать `updateHighlight` каждый раз, когда мышь перемещается.
---
UserInputService.InputChanged:Connect(function(input, gameProcessed)
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		updateHighlight()
	end
end)

---
--### Инициализация
--Вызываем `updateHighlight` один раз при старте, чтобы установить начальное выделение.
---
updateHighlight()