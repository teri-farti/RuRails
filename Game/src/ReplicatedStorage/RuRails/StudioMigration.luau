local replacements = {}
replacements[ [====[local TrainEnginecar = script.Parent.Parent.TrainEnginecar
local VehicleSeat = TrainEnginecar.ChairPil.VehicleSeat
local Ometr = TrainEnginecar.Ometr
local TrainMoveSound = Ometr["Train Move Sound"]
local RootPart = script.Parent -- Предполагаем, что script.Parent - это основная часть поезда, которую мы хотим стабилизировать

-- Проверяем, существует ли уже BodyGyro, если нет, создаем его
local bodyGyro = RootPart:FindFirstChildOfClass("BodyGyro")
if not bodyGyro then
	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Parent = RootPart
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) -- Максимальный крутящий момент для сильной стабилизации
	bodyGyro.P = 20000 -- Пропорциональный коэффициент. Чем выше, тем сильнее стабилизация.
	bodyGyro.D = 1000 -- Демпфирующий коэффициент. Помогает избежать колебаний.
end

-- Функция для обновления целевой CFrame для BodyGyro
local function updateBodyGyroCFrame()
	local currentCFrame = RootPart.CFrame

	local _, y, _ = currentCFrame:ToOrientation() 

	local targetRotationCFrame = CFrame.fromOrientation(0, y, 0) 

	bodyGyro.CFrame = CFrame.new(currentCFrame.Position) * targetRotationCFrame
end

-- Переменная для хранения текущей скорости (за пределами Connect, чтобы сохранить ее)
local currentSpeed = 0 
local MAX_FORWARD_SPEED = 70
local ACCELERATION_RATE = 3
local DECELERATION_RATE = 1 -- Скорость обычного замедления при сбросе газа
local BRAKING_RATE = 5     -- Скорость активного торможения (при Throttle = -1)

VehicleSeat:GetPropertyChangedSignal("Throttle"):Connect(function()
	if VehicleSeat.Throttle == 1 then -- Движение вперед (разгон)
		while VehicleSeat.Throttle == 1 do
			RootPart.AssemblyLinearVelocity = RootPart.CFrame.RightVector * -currentSpeed -- Движение вперед по оси X-

			-- Управление угловой скоростью (поворотом)
			if RootPart.PovoInt.Value == 1 then
				RootPart.AssemblyAngularVelocity = RootPart.CFrame.YVector * 10
			elseif RootPart.PovoInt.Value == -1 then
				RootPart.AssemblyAngularVelocity = RootPart.CFrame.YVector * -10
			else
				RootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			end

			updateBodyGyroCFrame()

			if not TrainMoveSound.Playing then
				TrainMoveSound:Play()
			end
			if TrainEnginecar.par.Value.Value == false then
				TrainEnginecar.par.Value.Value = true
				TrainEnginecar.par.Part1.Smoke.Enabled = true
				TrainEnginecar.par.Part2.Smoke.Enabled = true
				TrainEnginecar.par.Part3.Smoke.Enabled = true
			end
			if currentSpeed > 40 then
				if TrainEnginecar.goom.Value.Value == false then
					TrainEnginecar.goom.Value.Value = true
					TrainEnginecar.goom.Part1.Smoke.Enabled = true
					TrainEnginecar.goom.Part2.Smoke.Enabled = true
					TrainEnginecar.goom.Part3.Smoke.Enabled = true
					TrainEnginecar.goom.Part4.Smoke.Enabled = true
				end
			end 
			task.wait(0.1) 
			if currentSpeed < MAX_FORWARD_SPEED then
				currentSpeed += ACCELERATION_RATE
			else
				currentSpeed = MAX_FORWARD_SPEED 
			end
		end
	elseif VehicleSeat.Throttle == 0 then -- Сброс газа (обычное замедление)
		while VehicleSeat.Throttle == 0 and math.abs(currentSpeed) > 0.1 do -- Замедляемся, пока скорость не станет очень низкой
			RootPart.AssemblyLinearVelocity = RootPart.CFrame.RightVector * -currentSpeed 

			updateBodyGyroCFrame()

			-- Уменьшаем абсолютное значение скорости
			if currentSpeed > 0 then
				currentSpeed -= DECELERATION_RATE
			else -- Если вдруг скорость отрицательная (теоретически не должно быть, но для надежности)
				currentSpeed += DECELERATION_RATE
			end
			if math.abs(currentSpeed) < 0.1 then currentSpeed = 0 end 

			task.wait(0.1)
		end
		if math.abs(currentSpeed) <= 1 then 
			RootPart.AssemblyLinearVelocity = Vector3.new(0,0,0) 
			if TrainMoveSound.Playing then 
				TrainMoveSound:Stop()
			end
			if TrainEnginecar.par.Value.Value == true then
				TrainEnginecar.par.Value.Value = false
				TrainEnginecar.par.Part1.Smoke.Enabled = false
				TrainEnginecar.par.Part2.Smoke.Enabled = false
				TrainEnginecar.par.Part3.Smoke.Enabled = false
			end
			if currentSpeed < 40 then
				if TrainEnginecar.goom.Value.Value == true then
					TrainEnginecar.goom.Value.Value = false
					TrainEnginecar.goom.Part1.Smoke.Enabled = false
					TrainEnginecar.goom.Part2.Smoke.Enabled = false
					TrainEnginecar.goom.Part3.Smoke.Enabled = false
					TrainEnginecar.goom.Part4.Smoke.Enabled = false
				end
			end 
		end
	elseif VehicleSeat.Throttle == -1 then -- Торможение (кнопка "назад" используется только как тормоз)
		while VehicleSeat.Throttle == -1 and math.abs(currentSpeed) > 0.1 do -- Тормозим, пока скорость не станет очень низкой
			RootPart.AssemblyLinearVelocity = RootPart.CFrame.RightVector * -currentSpeed 

			updateBodyGyroCFrame()

			-- Уменьшаем абсолютное значение скорости с более быстрой скоростью торможения
			if currentSpeed > 0 then
				currentSpeed -= BRAKING_RATE
			else -- Если вдруг скорость отрицательная (на случай, если поезд двигался назад до этого изменения)
				currentSpeed += BRAKING_RATE
			end
			if math.abs(currentSpeed) < 0.1 then currentSpeed = 0 end 

			task.wait(0.1)
		end
		if math.abs(currentSpeed) <= 1 then -- Полностью остановились
			RootPart.AssemblyLinearVelocity = Vector3.new(0,0,0) 
			if TrainMoveSound.Playing then 
				TrainMoveSound:Stop()
			end
			if TrainEnginecar.par.Value.Value == true then
				TrainEnginecar.par.Value.Value = false
				TrainEnginecar.par.Part1.Smoke.Enabled = false
				TrainEnginecar.par.Part2.Smoke.Enabled = false
				TrainEnginecar.par.Part3.Smoke.Enabled = false
			end
			if currentSpeed < 40 then
				if TrainEnginecar.goom.Value.Value == true then
					TrainEnginecar.goom.Value.Value = false
					TrainEnginecar.goom.Part1.Smoke.Enabled = false
					TrainEnginecar.goom.Part2.Smoke.Enabled = false
					TrainEnginecar.goom.Part3.Smoke.Enabled = false
					TrainEnginecar.goom.Part4.Smoke.Enabled = false
				end
			end 
		end
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).Register(script)
]====]
replacements[ [====[local TweenService = game:GetService("TweenService")

local debounse = false
local acriv = true

-- точки открыто/закрыто
local op = script.Parent.Parent.Parent.two
local cl = script.Parent.Parent.Parent.one

-- сама дверь
local pa = script.Parent.Parent.Parent.Loops
-- петля
local motor = script.Parent.Parent.Parent.Parent.Right.Loops

-- запоминаем базовый C0
local baseC0 = motor.C0

-- считаем угол между векторами, но ограничиваем
local function getAngle(hinge, fromPart, toPart)
	local fromRelative = hinge.CFrame:ToObjectSpace(fromPart.CFrame)
	local toRelative = hinge.CFrame:ToObjectSpace(toPart.CFrame)

	local v1 = Vector2.new(fromRelative.LookVector.X, fromRelative.LookVector.Z).Unit
	local v2 = Vector2.new(toRelative.LookVector.X, toRelative.LookVector.Z).Unit

	local dot = math.clamp(v1:Dot(v2), -1, 1)
	local angle = math.acos(dot)

	-- направление (право/лево)
	local cross = v1.X * v2.Y - v1.Y * v2.X
	if cross < 0 then
		angle = -angle
	end

	-- ограничиваем максимум до 125 градусов
	local maxAngle = math.rad(105)
	if math.abs(angle) > maxAngle then
		angle = maxAngle * (angle > 0 and 1 or -1)
	end

	return angle
end

local openAngle = getAngle(pa, cl, op)
local closeAngle = 0

-- твиним
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut)

local function setDoor(angle)
	local goal = {}
	goal.C0 = baseC0 * CFrame.Angles(angle, 0, 0) -- вращение по Y (ось вверх)
	TweenService:Create(motor, tweenInfo, goal):Play()
end

-- обработка
script.Parent.Triggered:Connect(function()
	if debounse then return end
	debounse = true

	if acriv then
		acriv = false
		script.Parent.Parent.Open:Play()
		setDoor(openAngle)
	else
		acriv = true
		script.Parent.Parent.Close:Play()
		setDoor(closeAngle)
	end

	task.wait(1)
	debounse = false
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Door")
]====]
replacements[ [====[--------------------- TEMPLATE WEAPON ---------------------------
--edited by DestinyHarbinger
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- TOOL DATA -----
-- How much damage a bullet does
local Damage = 35
-- How many times per second the gun can fire
local FireRate = 1 / 5.5
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 350
-- In radians the minimum accuracy penalty
local MinSpread = 0.005
-- In radian the maximum accuracy penalty
local MaxSpread = 0.07
-- Number of bullets in a clip
local ClipSize = 35
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.ak47
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = .5
-- Time it takes to reload weapon
local ReloadTime = 2.1
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false
local Pitch = script.Parent.Handle.FireSound

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil


local RecoilAnim
local RecoilTrack = nil

local ReloadAnim
local ReloadTrack = nil

local IconURL = Tool.TextureId  
local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()


-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	
	local shell = Instance.new("Part")
	shell.CFrame = Tool.Handle.CFrame * CFrame.fromEulerAnglesXYZ(1.5,0,0)
	shell.Size = Vector3.new(1,1,1)
	shell.BrickColor = BrickColor.new(226)
	shell.Parent = game.Workspace
	shell.CFrame = script.Parent.Handle.CFrame
	shell.CanCollide = false
	shell.Transparency = 0
	shell.BottomSurface = 0
	shell.TopSurface = 0
	shell.Name = "Shell"
	shell.Velocity = Tool.Handle.CFrame.lookVector * 35 + Vector3.new(math.random(-10,10),20,math.random(-10,20))
	shell.RotVelocity = Vector3.new(0,200,0)
	DebrisService:AddItem(shell, 1)

	local shellmesh = Instance.new("SpecialMesh")
	shellmesh.Scale = Vector3.new(.15,.4,.15)
	shellmesh.Parent = shell
	
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			if ReloadTrack then
				ReloadTrack:Play()
			end
			script.Parent.Handle.Reload:Play()
			wait(ReloadTime)
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
			if ReloadTrack then
				ReloadTrack:Stop()
			end
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Pitch.Pitch = .8 + (math.random() * .5)
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
				--Handle.Smoke.Enabled=true --This is optional
			end
			if MyMouse then
				local targetPoint = MyMouse.Hit.p
				local shootDirection = (targetPoint - Handle.Position).unit
				-- Adjust the shoot direction randomly off by a little bit to account for recoil
				shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread) * shootDirection
				local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
				local bullet
				-- Create a bullet here
				if hitObject then
					bullet = CreateBullet(bulletPos)
				end
				if hitObject and hitObject.Parent then
					local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
					if hitHumanoid then
						local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
						if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						elseif not hitPlayer then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		Handle.Flash.Enabled = false
		IsShooting = false
		--Handle.Smoke.Enabled=false --This is optional
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end

function OnKeyDown(key)
	if string.lower(key) == 'r' then
		Reload()
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		Reload()
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end)
end


function OnEquipped(mouse)
	Handle.EquipSound:Play()
	Handle.EquipSound2:Play()
	Handle.UnequipSound:Stop()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	ReloadAnim = WaitForChild(Tool, 'Reload')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end
	
	if ReloadAnim then
		ReloadTrack = MyHumanoid:LoadAnimation(ReloadAnim)
	end

	if MyMouse then
		-- Disable mouse icon
		MyMouse.Icon = "http://www.roblox.com/asset/?id=18662154"
		MyMouse.Button1Down:connect(OnMouseDown)
		MyMouse.Button1Up:connect(OnMouseUp)
		MyMouse.KeyDown:connect(OnKeyDown)
	end
end


-- Unequip logic here
function OnUnequipped()
	Handle.UnequipSound:Play()
	Handle.EquipSound:Stop()
	Handle.EquipSound2:Stop()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui.Parent = nil
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
	if ReloadTrack then
		ReloadTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end
]====] ] = [====[local inputCleanup
--------------------- TEMPLATE WEAPON ---------------------------
--edited by DestinyHarbinger
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- TOOL DATA -----
-- How much damage a bullet does
local Damage = 35
-- How many times per second the gun can fire
local FireRate = 1 / 5.5
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 350
-- In radians the minimum accuracy penalty
local MinSpread = 0.005
-- In radian the maximum accuracy penalty
local MaxSpread = 0.07
-- Number of bullets in a clip
local ClipSize = 35
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.ak47
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = .5
-- Time it takes to reload weapon
local ReloadTime = 2.1
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false
local Pitch = script.Parent.Handle.FireSound

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil


local RecoilAnim
local RecoilTrack = nil

local ReloadAnim
local ReloadTrack = nil

local IconURL = Tool.TextureId  
local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()


-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	
	local shell = Instance.new("Part")
	shell.CFrame = Tool.Handle.CFrame * CFrame.fromEulerAnglesXYZ(1.5,0,0)
	shell.Size = Vector3.new(1,1,1)
	shell.BrickColor = BrickColor.new(226)
	shell.Parent = game.Workspace
	shell.CFrame = script.Parent.Handle.CFrame
	shell.CanCollide = false
	shell.Transparency = 0
	shell.BottomSurface = 0
	shell.TopSurface = 0
	shell.Name = "Shell"
	shell.Velocity = Tool.Handle.CFrame.lookVector * 35 + Vector3.new(math.random(-10,10),20,math.random(-10,20))
	shell.RotVelocity = Vector3.new(0,200,0)
	DebrisService:AddItem(shell, 1)

	local shellmesh = Instance.new("SpecialMesh")
	shellmesh.Scale = Vector3.new(.15,.4,.15)
	shellmesh.Parent = shell
	
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			if ReloadTrack then
				ReloadTrack:Play()
			end
			script.Parent.Handle.Reload:Play()
			wait(ReloadTime)
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
			if ReloadTrack then
				ReloadTrack:Stop()
			end
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Pitch.Pitch = .8 + (math.random() * .5)
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
				--Handle.Smoke.Enabled=true --This is optional
			end
			if MyMouse then
				local targetPoint = MyMouse.Hit.p
				local shootDirection = (targetPoint - Handle.Position).unit
				-- Adjust the shoot direction randomly off by a little bit to account for recoil
				shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread) * shootDirection
				local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
				local bullet
				-- Create a bullet here
				if hitObject then
					bullet = CreateBullet(bulletPos)
				end
				if hitObject and hitObject.Parent then
					local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
					if hitHumanoid then
						local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
						if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						elseif not hitPlayer then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		Handle.Flash.Enabled = false
		IsShooting = false
		--Handle.Smoke.Enabled=false --This is optional
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end




function OnEquipped(mouse)
	Handle.EquipSound:Play()
	Handle.EquipSound2:Play()
	Handle.UnequipSound:Stop()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	ReloadAnim = WaitForChild(Tool, 'Reload')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end
	
	if ReloadAnim then
		ReloadTrack = MyHumanoid:LoadAnimation(ReloadAnim)
	end

if inputCleanup then inputCleanup() end
inputCleanup = require(game.ReplicatedStorage.RuRails.WeaponInput).Bind(Tool,MyMouse,OnMouseDown,OnMouseUp,Reload)
end


-- Unequip logic here
function OnUnequipped()
	if inputCleanup then inputCleanup(); inputCleanup=nil end
	Handle.UnequipSound:Play()
	Handle.EquipSound:Stop()
	Handle.EquipSound2:Stop()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui:Destroy()
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
	if ReloadTrack then
		ReloadTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end
]====]
replacements[ [====[local speedValue = script.Parent.Parent.Parent.Parent.Top
local needle = script.Parent
local maxSpeed = 10000
local minAngle = math.rad(240)   -- угол стрелки на 0 км/ч
local maxAngle = math.rad(120)   -- угол стрелки на 120 км/ч

-- Настройки анимации
local responseSpeed = 4           -- скорость реакции стрелки
local overshootFactor = 0.15      -- подпрыгивание при ускорении
local shakeFactor = 0.02          -- тряска при торможении
local nonlinearPower = 1.5        -- сила нелинейности (1 = линейно, >1 = низкие скорости медленнее)

-- Состояние стрелки
local currentAngle = maxAngle       -- стартуем с максимального угла для обратного вращения
local targetAngle = maxAngle
local previousSpeed = speedValue.Value
local shakeOffset = 0

-- Функция нелинейного расчета угла
local function nonlinearRatio(speed)
	local ratio = math.clamp(speed / maxSpeed, 0, 1)
	return ratio ^ nonlinearPower
end

-- Обновление целевого угла (обратное вращение)
local function updateTargetAngle(speed)
	local ratio = nonlinearRatio(speed)
	-- Обратное движение: при speed=0 → maxAngle, при speed=max → minAngle
	targetAngle = maxAngle - (maxAngle - minAngle) * ratio
end

-- Подписка на изменение скорости
speedValue.Changed:Connect(updateTargetAngle)
updateTargetAngle(speedValue.Value)

-- Главный цикл обновления стрелки
spawn(function()
	while true do
		local dt = wait(0.03) -- ~30 FPS

		-- Разница между текущим и целевым углом
		local diff = targetAngle - currentAngle

		-- Подпрыгивание при ускорении
		local overshoot = (diff / (maxAngle - minAngle)) * overshootFactor

		-- Тряска при торможении
		if previousSpeed > speedValue.Value then
			shakeOffset = math.sin(tick() * 50) * shakeFactor * math.abs(previousSpeed - speedValue.Value) / maxSpeed
		else
			shakeOffset = 0
		end

		-- Плавное движение стрелки с инерцией
		currentAngle = currentAngle + diff * math.clamp(dt * responseSpeed, 0, 1) + overshoot + shakeOffset

		-- Применяем поворот относительно родителя спидометра
		needle.CFrame = needle.Parent.Parent.CFrame * CFrame.Angles(currentAngle, 0, 0)

		previousSpeed = speedValue.Value
	end
end)

]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindGauge(script,"Top")
]====]
replacements[ [====[local UserInputService = game:GetService("UserInputService")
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
updateHighlight()]====] ] = [====[require(game.ReplicatedStorage:WaitForChild("RuRails").ClientInput).Start(script.Parent)
]====]
replacements[ [====[local TweenService = game:GetService("TweenService")

local debounse = false
local acriv = true

-- точки открыто/закрыто
local op = script.Parent.Parent.Parent.two
local cl = script.Parent.Parent.Parent.one

-- сама дверь
local pa = script.Parent.Parent.Parent.Loops
-- петля
local motor = script.Parent.Parent.Parent.Parent.Left.Loops

-- запоминаем базовый C0
local baseC0 = motor.C0

-- считаем угол между векторами, но ограничиваем
local function getAngle(hinge, fromPart, toPart)
	local fromRelative = hinge.CFrame:ToObjectSpace(fromPart.CFrame)
	local toRelative = hinge.CFrame:ToObjectSpace(toPart.CFrame)

	local v1 = Vector2.new(fromRelative.LookVector.X, fromRelative.LookVector.Z).Unit
	local v2 = Vector2.new(toRelative.LookVector.X, toRelative.LookVector.Z).Unit

	local dot = math.clamp(v1:Dot(v2), -1, 1)
	local angle = math.acos(dot)

	-- направление (право/лево)
	local cross = v1.X * v2.Y - v1.Y * v2.X
	if cross < 0 then
		angle = -angle
	end

	-- ограничиваем максимум до 125 градусов
	local maxAngle = math.rad(105)
	if math.abs(angle) > maxAngle then
		angle = maxAngle * (angle > 0 and 1 or -1)
	end

	return angle
end

local openAngle = getAngle(pa, cl, op)
local closeAngle = 0

-- твиним
local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.InOut)

local function setDoor(angle)
	local goal = {}
	goal.C0 = baseC0 * CFrame.Angles(angle, 0, 0) -- вращение по Y (ось вверх)
	TweenService:Create(motor, tweenInfo, goal):Play()
end

-- обработка
script.Parent.Triggered:Connect(function()
	if debounse then return end
	debounse = true

	if acriv then
		acriv = false
		script.Parent.Parent.Open:Play()
		setDoor(openAngle)
	else
		acriv = true
		script.Parent.Parent.Close:Play()
		setDoor(closeAngle)
	end

	task.wait(1)
	debounse = false
end)
]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Door")
]====]
replacements[ [====[local Ser = game:GetService("UserInputService")
script.Parent.Equipped:Connect(function()
	Ser.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Backspace then
			script.Parent.RemoteEvent:FireServer()
		elseif input.KeyCode == Enum.KeyCode.R then
			script.Parent.RemoteEvent:FireServer("rec")
		end
	end)
	game.Players.LocalPlayer.PlayerGui.Button.Del.Activated:Connect(function()
		script.Parent.RemoteEvent:FireServer()
	end)
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		script.Parent.RemoteEvent:FireServer("rec")
	end)
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[-- Made by TheAlterShadow

-- Arms are deletable and wont affect the script, makesure you always rename (Ex: LightArm1) and must have the same properties when re-adding another arm.

-- Best, Lighting Technology is Set to "Future" for more realistic vibe

-- while true do fuction cause lag, this solution is best.


local lights = {
	{
		lightpart = script.Parent.LightArm2.Light,
		pointlight = script.Parent.LightArm2.Light.LightSource,
		FX = script.Parent.LightArm2.Light.LightBeamFX
	}
}

-- Function to update lights based on time
local function updateLights()
	local time = game.Lighting:GetMinutesAfterMidnight()

	-- 24h Format
	local Day = time >= 6 * 60 and time <= 17 * 60   -- Between 6 AM and 5 PM
	local Night = time > 17 * 60 or time < 6 * 60    -- After 5 PM or before 6 AM

	for _, light in ipairs(lights) do
		if Day then
			-- Reset lights if after 7 AM
			light.lightpart.Material = Enum.Material.SmoothPlastic
			light.pointlight.Enabled = false
			light.FX.Enabled = false
		end
		if Night then
			-- Set lights to Neon if after 5 PM
			light.lightpart.Material = Enum.Material.Neon
			light.pointlight.Enabled = true
			light.FX.Enabled = true

			light.lightpart.LightSource.Brightness = 0.8 -- change brightness
		end
	end
end

-- Timer to update lights every 1 second
local lastUpdateTime = 0
game:GetService("RunService").Heartbeat:Connect(function()
	local currentTime = tick() -- Get the current time
	if currentTime - lastUpdateTime >= 1 then  -- Only update once per second
		updateLights()
		lastUpdateTime = currentTime
	end
end)]====] ] = [====[game:GetService("CollectionService"):AddTag(script.Parent,"RR_StreetLight")
]====]
replacements[ [====[script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr)
	local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(script.Parent.Name):Clone()
	tool.Parent = workspace
	tool.Handle.Position = script.Parent.Handle.Position
	script.Parent.Top.Parent = tool
	script.Parent:Destroy()
	plr.Character.ScriptRunZ.kg.Value -= 1
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[pos = workspace["Ne Igra"].pos.Position.X
while wait(1) do
	script.Parent.Parent.Parent.Parent.Speed.Value = math.floor(pos - script.Parent.Parent.Parent.Parent.Position.X) 
	if script.Parent.Parent.Parent.Parent.Speed.Value >= 0 then
		script.Parent.Text = script.Parent.Parent.Parent.Parent.Speed.Value .."M/H"
	end

	if script.Parent.Parent.Parent.Parent.Speed.Value  > 0 then
		script.Parent.Parent.Parent.Parent.Top.Value -= math.floor(script.Parent.Parent.Parent.Parent.Speed.Value / 2)
	end
	if script.Parent.Parent.Parent.Parent.Speed.Value  > 20 then
		script.Parent.Parent.Parent.Parent.Parent["Joint Breaker Brick by Zonex64"].Toucheds.Enabled = true
	else
		script.Parent.Parent.Parent.Parent.Parent["Joint Breaker Brick by Zonex64"].Toucheds.Enabled = false
	end
	pos = script.Parent.Parent.Parent.Parent.Position.X
end

]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[-- Скрипт внутрь NPC (R15)
local npc = script.Parent
local humanoid = npc:FindFirstChildOfClass("Humanoid")
if not humanoid then return end

-- Функция для создания шарнира
local function makeSocket(part0, part1, c0, c1)
	if not (part0 and part1) then return end

	local att0 = Instance.new("Attachment")
	att0.CFrame = c0 or CFrame.new()
	att0.Parent = part0

	local att1 = Instance.new("Attachment")
	att1.CFrame = c1 or CFrame.new()
	att1.Parent = part1

	local socket = Instance.new("BallSocketConstraint")
	socket.Attachment0 = att0
	socket.Attachment1 = att1
	socket.Parent = part0

	socket.LimitsEnabled = true
	socket.UpperAngle = 45
	socket.TwistLimitsEnabled = true
	socket.TwistLowerAngle = -45
	socket.TwistUpperAngle = 45
end

-- Создаём рэгдолл
local function ragdollifyR15(character)
	-- Удаляем Motor6D

	-- Соединения для R15
	local head = character:FindFirstChild("Head")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local lowerTorso = character:FindFirstChild("LowerTorso")

	local leftUpperArm = character:FindFirstChild("LeftUpperArm")
	local leftLowerArm = character:FindFirstChild("LeftLowerArm")
	local leftHand = character:FindFirstChild("LeftHand")

	local rightUpperArm = character:FindFirstChild("RightUpperArm")
	local rightLowerArm = character:FindFirstChild("RightLowerArm")
	local rightHand = character:FindFirstChild("RightHand")

	local leftUpperLeg = character:FindFirstChild("LeftUpperLeg")
	local leftLowerLeg = character:FindFirstChild("LeftLowerLeg")
	local leftFoot = character:FindFirstChild("LeftFoot")

	local rightUpperLeg = character:FindFirstChild("RightUpperLeg")
	local rightLowerLeg = character:FindFirstChild("RightLowerLeg")
	local rightFoot = character:FindFirstChild("RightFoot")
	


	makeSocket(upperTorso, head, CFrame.new(0, 0.5, 0), CFrame.new(0, -0.5, 0))
	makeSocket(upperTorso, lowerTorso, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(upperTorso, leftUpperArm, CFrame.new(-0.5, 0.4, 0), CFrame.new(0.5, 0.4, 0))
	makeSocket(leftUpperArm, leftLowerArm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(leftLowerArm, leftHand, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(upperTorso, rightUpperArm, CFrame.new(0.5, 0.4, 0), CFrame.new(-0.5, 0.4, 0))
	makeSocket(rightUpperArm, rightLowerArm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(rightLowerArm, rightHand, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(lowerTorso, leftUpperLeg, CFrame.new(-0.3, -0.5, 0), CFrame.new(0.3, 0.5, 0))
	makeSocket(leftUpperLeg, leftLowerLeg, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(leftLowerLeg, leftFoot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(lowerTorso, rightUpperLeg, CFrame.new(0.3, -0.5, 0), CFrame.new(-0.3, 0.5, 0))
	makeSocket(rightUpperLeg, rightLowerLeg, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(rightLowerLeg, rightFoot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	-- Физика
	for _, part in pairs(character:GetChildren()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = true
		end
	end

	-- Добавляем BoolValue "IsCorpse"
	if not character:FindFirstChild("IsCorpse") then
		local corpseFlag = Instance.new("BoolValue")
		corpseFlag.Name = "IsCorpse"
		corpseFlag.Value = true
		corpseFlag.Parent = character
	end
	if character:FindFirstChild("Gun") then
		local bulka = game.ReplicatedStorage.Models.Tools["Gun"]:Clone()
		bulka.Handle.CFrame = character["Gun"].Handle.CFrame
		bulka.Parent = workspace
		character["Gun"]:Destroy()
	end
	if character:FindFirstChild("AK47") then
		local bulka = game.ReplicatedStorage.Models.Tools["AK47"]:Clone()
		bulka.Handle.CFrame = character["AK47"].Handle.CFrame
		bulka.Parent = workspace
		character["AK47"]:Destroy()
	end
	-- Убираем аниматор и сам Humanoid (чтобы Roblox не ресетил позу и не удалял модель)
	if humanoid:FindFirstChild("Animator") then
		humanoid.Animator:Destroy()
		humanoid.HumanoidDescription:Destroy()
		humanoid.Status:Destroy()
		humanoid.HeadScale:Destroy()
		humanoid.BodyWidthScale:Destroy()
		humanoid.BodyTypeScale:Destroy()
		humanoid.BodyProportionScale:Destroy()
		humanoid.BodyHeightScale:Destroy()
		humanoid.BodyDepthScale:Destroy()
	end
	task.wait(0.1)
	for _, motor in pairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			if motor.Name ~= "HandleSSS" then
				motor:Destroy()
			end
		end
	end
end

-- Событие смерти
humanoid.Died:Connect(function()
	task.wait(0.1)

	if npc:FindFirstChild("Animate") then npc.Animate:Destroy() end
	if npc:FindFirstChild("Follow") then npc.Follow:Destroy() end
	if npc:FindFirstChild("Health") then npc.Health:Destroy() end
	if npc:FindFirstChild("NPC") then npc.NPC:Destroy() end
	if npc:FindFirstChild("UpperTorso") and npc.UpperTorso:FindFirstChild("Attack") then
		npc.UpperTorso.Attack:Destroy()
	end

	ragdollifyR15(npc)

	-- труп можно удалять вручную через Debris, если нужно:
	-- game:GetService("Debris"):AddItem(npc, 30)
end)
]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[local attac = true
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
end)]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[local attac = true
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
		human.Health = human.Health - 25
		attackAnimation:Play()
		script.Parent.SwordSlash:Play()
		wait(2)
		nomalAnimation:Play()
		attac = true
	end
end)]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr, event)
	if event == nil then
		local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(script.Parent.Name):Clone()
		tool.Parent = workspace
		tool.Handle.Position = script.Parent.Handle.Position
		script.Parent:Destroy()
		plr.Character.ScriptRunZ.kg.Value -= 1
	end
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[--------------------- TEMPLATE WEAPON ---------------------------
--edited by DestinyHarbinger
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- TOOL DATA -----
-- How much damage a bullet does
local Damage = 14
-- How many times per second the gun can fire
local FireRate = 1 / 5.5
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 350
-- In radians the minimum accuracy penalty
local MinSpread = 0.005
-- In radian the maximum accuracy penalty
local MaxSpread = 0.07
-- Number of bullets in a clip
local ClipSize = 7
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.gun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = .5
-- Time it takes to reload weapon
local ReloadTime = 2.1
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false
local Pitch = script.Parent.Handle.FireSound

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil


local RecoilAnim
local RecoilTrack = nil

local ReloadAnim
local ReloadTrack = nil

local IconURL = Tool.TextureId  
local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()


-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	
	local shell = Instance.new("Part")
	shell.CFrame = Tool.Handle.CFrame * CFrame.fromEulerAnglesXYZ(1.5,0,0)
	shell.Size = Vector3.new(1,1,1)
	shell.BrickColor = BrickColor.new(226)
	shell.Parent = game.Workspace
	shell.CFrame = script.Parent.Handle.CFrame
	shell.CanCollide = false
	shell.Transparency = 0
	shell.BottomSurface = 0
	shell.TopSurface = 0
	shell.Name = "Shell"
	shell.Velocity = Tool.Handle.CFrame.lookVector * 35 + Vector3.new(math.random(-10,10),20,math.random(-10,20))
	shell.RotVelocity = Vector3.new(0,200,0)
	DebrisService:AddItem(shell, 1)

	local shellmesh = Instance.new("SpecialMesh")
	shellmesh.Scale = Vector3.new(.15,.4,.15)
	shellmesh.Parent = shell
	
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			if ReloadTrack then
				ReloadTrack:Play()
			end
			script.Parent.Handle.Reload:Play()
			wait(ReloadTime)
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			--WeaponGui.Reload.Visible = false
			if ReloadTrack then
				ReloadTrack:Stop()
			end
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Pitch.Pitch = .8 + (math.random() * .5)
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
				--Handle.Smoke.Enabled=true --This is optional
			end
			if MyMouse then
				local targetPoint = MyMouse.Hit.p
				local shootDirection = (targetPoint - Handle.Position).unit
				-- Adjust the shoot direction randomly off by a little bit to account for recoil
				shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread) * shootDirection
				local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
				local bullet
				-- Create a bullet here
				if hitObject then
					bullet = CreateBullet(bulletPos)
				end
				if hitObject and hitObject.Parent then
					local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
					if hitHumanoid then
						local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
						if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						elseif not hitPlayer then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		Handle.Flash.Enabled = false
		IsShooting = false
		--Handle.Smoke.Enabled=false --This is optional
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end

function OnKeyDown(key)
	if string.lower(key) == 'r' then
		Reload()
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		Reload()
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end)
end


function OnEquipped(mouse)
	Handle.EquipSound:Play()
	Handle.EquipSound2:Play()
	Handle.UnequipSound:Stop()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	ReloadAnim = WaitForChild(Tool, 'Reload')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end
	
	if ReloadAnim then
		ReloadTrack = MyHumanoid:LoadAnimation(ReloadAnim)
	end

	if MyMouse then
		-- Disable mouse icon
		MyMouse.Icon = "http://www.roblox.com/asset/?id=18662154"
		MyMouse.Button1Down:connect(OnMouseDown)
		MyMouse.Button1Up:connect(OnMouseUp)
		MyMouse.KeyDown:connect(OnKeyDown)
	end
end


-- Unequip logic here
function OnUnequipped()
	Handle.UnequipSound:Play()
	Handle.EquipSound:Stop()
	Handle.EquipSound2:Stop()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui.Parent = nil
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
	if ReloadTrack then
		ReloadTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end
]====] ] = [====[local inputCleanup
--------------------- TEMPLATE WEAPON ---------------------------
--edited by DestinyHarbinger
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- TOOL DATA -----
-- How much damage a bullet does
local Damage = 14
-- How many times per second the gun can fire
local FireRate = 1 / 5.5
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 350
-- In radians the minimum accuracy penalty
local MinSpread = 0.005
-- In radian the maximum accuracy penalty
local MaxSpread = 0.07
-- Number of bullets in a clip
local ClipSize = 7
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.gun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = .5
-- Time it takes to reload weapon
local ReloadTime = 2.1
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false
local Pitch = script.Parent.Handle.FireSound

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil


local RecoilAnim
local RecoilTrack = nil

local ReloadAnim
local ReloadTrack = nil

local IconURL = Tool.TextureId  
local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()


-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	
	local shell = Instance.new("Part")
	shell.CFrame = Tool.Handle.CFrame * CFrame.fromEulerAnglesXYZ(1.5,0,0)
	shell.Size = Vector3.new(1,1,1)
	shell.BrickColor = BrickColor.new(226)
	shell.Parent = game.Workspace
	shell.CFrame = script.Parent.Handle.CFrame
	shell.CanCollide = false
	shell.Transparency = 0
	shell.BottomSurface = 0
	shell.TopSurface = 0
	shell.Name = "Shell"
	shell.Velocity = Tool.Handle.CFrame.lookVector * 35 + Vector3.new(math.random(-10,10),20,math.random(-10,20))
	shell.RotVelocity = Vector3.new(0,200,0)
	DebrisService:AddItem(shell, 1)

	local shellmesh = Instance.new("SpecialMesh")
	shellmesh.Scale = Vector3.new(.15,.4,.15)
	shellmesh.Parent = shell
	
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			if ReloadTrack then
				ReloadTrack:Play()
			end
			script.Parent.Handle.Reload:Play()
			wait(ReloadTime)
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			--WeaponGui.Reload.Visible = false
			if ReloadTrack then
				ReloadTrack:Stop()
			end
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Pitch.Pitch = .8 + (math.random() * .5)
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
				--Handle.Smoke.Enabled=true --This is optional
			end
			if MyMouse then
				local targetPoint = MyMouse.Hit.p
				local shootDirection = (targetPoint - Handle.Position).unit
				-- Adjust the shoot direction randomly off by a little bit to account for recoil
				shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread) * shootDirection
				local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
				local bullet
				-- Create a bullet here
				if hitObject then
					bullet = CreateBullet(bulletPos)
				end
				if hitObject and hitObject.Parent then
					local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
					if hitHumanoid then
						local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
						if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						elseif not hitPlayer then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		Handle.Flash.Enabled = false
		IsShooting = false
		--Handle.Smoke.Enabled=false --This is optional
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end




function OnEquipped(mouse)
	Handle.EquipSound:Play()
	Handle.EquipSound2:Play()
	Handle.UnequipSound:Stop()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	ReloadAnim = WaitForChild(Tool, 'Reload')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end
	
	if ReloadAnim then
		ReloadTrack = MyHumanoid:LoadAnimation(ReloadAnim)
	end

if inputCleanup then inputCleanup() end
inputCleanup = require(game.ReplicatedStorage.RuRails.WeaponInput).Bind(Tool,MyMouse,OnMouseDown,OnMouseUp,Reload)
end


-- Unequip logic here
function OnUnequipped()
	if inputCleanup then inputCleanup(); inputCleanup=nil end
	Handle.UnequipSound:Play()
	Handle.EquipSound:Stop()
	Handle.EquipSound2:Stop()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui:Destroy()
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
	if ReloadTrack then
		ReloadTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end
]====]
replacements[ [====[function Zapravka(hit, Dop)
	script.Parent.Parent.Top.Value += Dop
	hit.Parent:Destroy()
	script.Parent.Fire:Play()
	script.Parent.Parent.Parent["Main Conveyor"].Scripts.Enabled = true
end



script.Parent.Touched:Connect(function(hit)
	if script.Parent.Parent.Top.Value <= 10000 then
		if hit.Parent.Name == "Сanister" then
			Zapravka(hit, 1000)
		end
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindFuel(script.Parent)
]====]
replacements[ [====[--------------------- TEMPLATE ASSAULT RIFLE WEAPON ---------------------------
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- MAGIC NUMBERS ABOUT THE TOOL -----
-- How much damage a bullet does
local Damage = 10
-- How many times per second the gun can fire
local FireRate = 1 / 13
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 400
-- In radians the minimum accuracy penalty
local MinSpread = 0.008
-- In radian the maximum accuracy penalty
local MaxSpread = 0.1
-- Number of bullets in a clip
local ClipSize = 100
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.minigun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = 0.013
-- Time it takes to reload weapon
local ReloadTime = 2.3
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil

local RecoilAnim
local RecoilTrack = nil

local IconURL = Tool.TextureId  -- URL to the weapon icon asset

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()

-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			script.Parent.Handle.Reload:Play()
			wait(ReloadTime)
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
			end
			if MyMouse then
				local targetPoint = MyMouse.Hit.p
				local shootDirection = (targetPoint - Handle.Position).unit
				-- Adjust the shoot direction randomly off by a little bit to account for recoil
				shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread) * shootDirection
				local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
				local bullet
				-- Create a bullet here
				if hitObject then
					bullet = CreateBullet(bulletPos)
				end
				if hitObject and hitObject.Parent then
					local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
					if hitHumanoid then
						local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
						if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						elseif not hitPlayer then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						end
					end
				end
	
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			wait(FireRate)
		end
		Handle.Flash.Enabled = false
		IsShooting = false
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end

function OnKeyDown(key)
	if string.lower(key) == 'r' then
		Reload()
	end
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		Reload()
	end)
end


function OnEquipped(mouse)
	Handle.EquipSound:Play()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end

	if MyMouse then
		-- Disable mouse icon
		MyMouse.Icon = "http://www.roblox.com/asset/?id=18662154"
		MyMouse.Button1Down:connect(OnMouseDown)
		MyMouse.Button1Up:connect(OnMouseUp)
		MyMouse.KeyDown:connect(OnKeyDown)
	end
end


-- Unequip logic here
function OnUnequipped()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui.Parent = nil
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end
]====] ] = [====[local inputCleanup
--------------------- TEMPLATE ASSAULT RIFLE WEAPON ---------------------------
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- MAGIC NUMBERS ABOUT THE TOOL -----
-- How much damage a bullet does
local Damage = 10
-- How many times per second the gun can fire
local FireRate = 1 / 13
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 400
-- In radians the minimum accuracy penalty
local MinSpread = 0.008
-- In radian the maximum accuracy penalty
local MaxSpread = 0.1
-- Number of bullets in a clip
local ClipSize = 100
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.minigun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = 0.013
-- Time it takes to reload weapon
local ReloadTime = 2.3
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil

local RecoilAnim
local RecoilTrack = nil

local IconURL = Tool.TextureId  -- URL to the weapon icon asset

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()

-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			script.Parent.Handle.Reload:Play()
			wait(ReloadTime)
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
			end
			if MyMouse then
				local targetPoint = MyMouse.Hit.p
				local shootDirection = (targetPoint - Handle.Position).unit
				-- Adjust the shoot direction randomly off by a little bit to account for recoil
				shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread,
																(0.5 - math.random()) * 2 * Spread) * shootDirection
				local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
				local bullet
				-- Create a bullet here
				if hitObject then
					bullet = CreateBullet(bulletPos)
				end
				if hitObject and hitObject.Parent then
					local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
					if hitHumanoid then
						local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
						if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						elseif not hitPlayer then
							TagHumanoid(hitHumanoid, MyPlayer)
							script.Parent.Damage:FireServer(hitHumanoid, Damage)
							--hitHumanoid:TakeDamage(Damage)
							if bullet then
								bullet:Destroy()
								bullet = nil
								--bullet.Transparency = 1
							end
							Spawn(UpdateTargetHit)
						end
					end
				end
	
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			wait(FireRate)
		end
		Handle.Flash.Enabled = false
		IsShooting = false
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end




function OnEquipped(mouse)
	Handle.EquipSound:Play()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end

if inputCleanup then inputCleanup() end
inputCleanup = require(game.ReplicatedStorage.RuRails.WeaponInput).Bind(Tool,MyMouse,OnMouseDown,OnMouseUp,Reload)
end


-- Unequip logic here
function OnUnequipped()
	if inputCleanup then inputCleanup(); inputCleanup=nil end
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui:Destroy()
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end
]====]
replacements[ [====[local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ToolsEvent = script.Parent.ToolsEvent

-- Загружаем анимацию один раз
local anim = nil

---
--### Функция: `ForeachPartInModel`
--Рекурсивно проходит по всем частям в модели и применяет к ним функцию.
	--`T` - модель/инстанс, который нужно обработать.
	--`rootPart` - корневая часть, к которой будут приварены найденные части.
	---
	local function ForeachPartInModel(model, rootPart)
		for _, child in ipairs(model:GetChildren()) do
			if child:IsA("BasePart") then -- BasePart включает Part, MeshPart, UnionOperation и т.д.
				child.CanCollide = false
				local weld = Instance.new("Weld")
				weld.Parent = child
				weld.Part0 = child
				weld.Part1 = rootPart
			elseif child:IsA("Model") then
				ForeachPartInModel(child, rootPart)
			end
		end
	end

---
--### Функция: `RemoveAllWelds`
--Рекурсивно удаляет все Weld'ы из модели.
---`instance` - модель/инстанс, из которого нужно удалить Weld'ы.
---
local function RemoveAllWelds(instance)
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("Weld") then
			child:Destroy()
		elseif child:IsA("Model") or child:IsA("BasePart") then -- Также проверяем части, так как Weld может быть их дочерним элементом
			RemoveAllWelds(child)
		end
	end
end

---
--### Обработчик событий сервера
--Этот код будет реагировать на события, отправленные клиентом.
	---
	ToolsEvent.OnServerEvent:Connect(function(plr, event, point, any2, any3)
		-- Загружаем анимацию, если она ещё не загружена
	if not anim and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
		anim = plr.Character:FindFirstChildOfClass("Humanoid"):LoadAnimation(script.Hard)
		anim.Looped = true
		anim.Priority = Enum.AnimationPriority.Action
	end

		-- Вспомогательная функция для обновления патронов/значений
	local function handleAmmunition(ammunitionType, characterValuePath, ammoSoundName)
		local valueObject = characterValuePath
		local amount = point.Parent.Amm.Value

		if valueObject and valueObject:IsA("IntValue") or valueObject:IsA("NumberValue") then
			valueObject.Value += amount
			amount = 0
			if point.Parent:FindFirstChild("Handle") then
				if point.Parent.Handle:FindFirstChild(ammoSoundName) then
					point.Parent.Handle[ammoSoundName]:Play()
					task.wait(0.0001)
					point.Parent:Destroy()
				end
			else
				if point.Parent.Parent.Handle:FindFirstChild(ammoSoundName) then
					point.Parent.Parent.Handle[ammoSoundName]:Play()
				end
				task.wait(0.0001)
				point.Parent.Parent:Destroy()
			end
		else
			warn("Invalid path for ammunition value:", ammunitionType)
		end
	end

		-- Таблица для сопоставления событий и функций
	local eventHandlers = {
		["XYZ"] = function()
			-- **Оставляем эти проверки, они по-прежнему важны для безопасности!**
			if point and point:IsA("BasePart") then
				point.CustomPhysicalProperties = PhysicalProperties.new(0)
				TweenService:Create(point, TweenInfo.new(0.001, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {Position = any2}):Play()
			else
				warn("ToolsServer: Received 'XYZ' event with invalid or non-BasePart 'point'. Client might have sent an invalid reference.")
			end
		end,    
		["non"] = function()
			-- **Оставляем эти проверки, они по-прежнему важны для безопасности!**
			if point and point:IsA("BasePart") then
				point.CustomPhysicalProperties = PhysicalProperties.new(0.7)
			else
				warn("ToolsServer: Received 'non' event with invalid or non-BasePart 'point'. Client might have sent an invalid reference.")
			end
		end,
			["Train"] = function()
				point.Parent.Parent = Workspace
				if point:FindFirstChild("Motor6D") then
					point.Motor6D:Destroy()
				end
			end,
			["NotTrain"] = function()
				if not point.Parent then return end

				local toolClone = nil
				if point.Parent:FindFirstChild("ThisMebel") then
					toolClone = ReplicatedStorage.Models.Mebel:FindFirstChild(point.Parent.Name):Clone()
				elseif point.Parent:FindFirstChild("ThisTool") then
					toolClone = ReplicatedStorage.Models.Tools:FindFirstChild(point.Parent.Name):Clone()
				end

				if toolClone then
					toolClone.Parent = Workspace.Models.Terain.Train.TrainEnginecar
					local motor = Instance.new("Motor6D")
					motor.Parent = toolClone.Handle
					motor.Part0 = Workspace.Models.Terain.Train.TrainEnginecar
					motor.Part1 = toolClone.Handle
					toolClone.Handle.Position = point.Position
					toolClone.Handle.Orientation = point.Orientation
					if anim and anim.IsPlaying then
						anim:Stop()
					end
					point.Parent:Destroy()
				end
			end,
			["AmmunitionAK47"] = function()
				handleAmmunition("AK47", any2.Arm.ak47, "Ammo")
			end,
			["AmmunitionGun"] = function()
				handleAmmunition("Gun", any2.Arm.gun, "Ammo")
			end,
			["AmmunitionMiniGun"] = function()
				handleAmmunition("MiniGun", any2.Arm.minigun, "Ammo")
			end,
			["AmmunitionRocketLauncher"] = function()
				handleAmmunition("RocketLauncher", any2.Arm.rocketlauncher, "Ammo")
			end,
			["AmmunitionShotGun"] = function()
				handleAmmunition("ShotGun", any2.Arm.shotgun, "Ammo") -- Убедитесь, что 'shotgun' - это прямой потомок 'any2.Arm' или другой путь
			end,
			["Bag"] = function()
				any2.leaderstats.Cash.Value += point.Value.Value
				task.wait(0.1)
				point.Parent:Destroy()
			end,
			["HatRUS"] = function()
				local character = any2.Character
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if not character or not humanoid or character:FindFirstChild("HatRUS") then return end

				local hat = Instance.new("Hat")
				hat.Name = "HatRUS"
				hat.Parent = character
				hat.AttachmentForward = Vector3.new(0, 0, -1)
				hat.AttachmentPos = Vector3.new(0, 0.092, 0)
				hat.AttachmentRight = Vector3.new(1, 0, 0)
				hat.AttachmentUp = Vector3.new(0, 1, 0)

				local handle = Instance.new("Part")
				handle.Name = "Handle"
				handle.Size = Vector3.new(0.01, 0.01, 0.01) -- Сделаем его очень маленьким, так как MeshPart будет отвечать за видимость
				handle.Transparency = 1 -- Скрываем handle
				handle.Parent = hat
				handle.CFrame = character:FindFirstChild("Head").CFrame * CFrame.new(0, humanoid.HeadScale.Value / 2, 0) -- Позиционируем относительно головы

				if point:FindFirstChildOfClass("MeshPart") or point:FindFirstChildOfClass("SpecialMesh") then
					point:Clone().Parent = handle
				else
					warn("HatRUS: No MeshPart or SpecialMesh found in 'point'")
				end

				humanoid.MaxHealth += 50
				humanoid.Health = humanoid.MaxHealth
				task.wait(0.1)
				point.Parent:Destroy()
			end,
			["HatSSSR"] = function()
				local character = any2.Character
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if not character or not humanoid or character:FindFirstChild("HatSSSR") then return end

				local hat = Instance.new("Hat")
				hat.Name = "HatSSSR"
				hat.Parent = character
				hat.AttachmentForward = Vector3.new(0, 0, -1)
				hat.AttachmentPos = Vector3.new(0, 0.092, 0)
				hat.AttachmentRight = Vector3.new(1, 0, 0)
				hat.AttachmentUp = Vector3.new(0, 1, 0)

				local handle = Instance.new("Part")
				handle.Name = "Handle"
				handle.Size = Vector3.new(0.01, 0.01, 0.01)
				handle.Transparency = 1
				handle.Parent = hat
				handle.CFrame = character:FindFirstChild("Head").CFrame * CFrame.new(0, humanoid.HeadScale.Value / 2, 0)

				if point:FindFirstChildOfClass("MeshPart") or point:FindFirstChildOfClass("SpecialMesh") then
					point:Clone().Parent = handle
				else
					warn("HatSSSR: No MeshPart or SpecialMesh found in 'point'")
				end

				humanoid.MaxHealth += 100
				humanoid.Health = humanoid.MaxHealth
				task.wait(0.1)
				point.Parent:Destroy()
			end,
			["Tool"] = function()
				if not point.Parent then return end
				local tool = ReplicatedStorage.Tools:FindFirstChild(point.Parent.Name):Clone()
				if tool then
					point.Parent:Destroy()
					tool.Parent = any2.Backpack
					if any2.Character and any2.Character:FindFirstChild("ScriptRunZ") and any2.Character.ScriptRunZ:FindFirstChild("kg") then
						any2.Character.ScriptRunZ.kg.Value += 1
					end
				end
			end,
			-- Закомментированный код из вашего исходного скрипта
			 ["false"] = function()
			     if point.Parent then
			         local tool = ReplicatedStorage.Models.Mebel:FindFirstChild(point.Parent.Name):Clone()
			         tool.Parent = plr.Character
			         tool.ThisMebel.Value = true
			         ForeachPartInModel(tool, any2.Character.PrimaryPart)
			         any2.Character.ScriptRunZ.kg.Value += 1
			         anim:Play()
			         point.Parent:Destroy()
			     end
			 end,
			 ["true"] = function()
			     if point.Parent then
			         local tool = ReplicatedStorage.Models.Mebel:FindFirstChild(point.Parent.Name):Clone()
			         tool.Handle.Position = point.Position
			         point.Parent:Destroy()
			         tool.Parent = Workspace
			        any2.Character.ScriptRunZ.kg.Value -= 1
			         anim:Stop()
			     end
			 end,
		}

		-- Вызываем соответствующий обработчик, если он существует
		local handler = eventHandlers[event]
		if handler then
			handler()
		end
	end)]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[local Ser = game:GetService("UserInputService")
script.Parent.Equipped:Connect(function()
	Ser.InputBegan:Connect(function(input, gameProcessed)
		if input.KeyCode == Enum.KeyCode.Backspace then
			script.Parent.RemoteEvent:FireServer()
		end
	end)
	game.Players.LocalPlayer.PlayerGui.Button.Del.Activated:Connect(function()
		script.Parent.RemoteEvent:FireServer()
	end)
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[local attac = true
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
end)]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr, getvar)
	if getvar == true then
		script.Parent.ScriptRunZ.speed.Value = 26
		script.Parent.ScriptRunZ.view.Value = 80
		script.Parent.ScriptRunZ.Script.run.Value = true
	elseif getvar == false then
		script.Parent.ScriptRunZ.Script.run.Value = false
	end
end)]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[-- Gradually regenerates the Humanoid's Health over time.

local REGEN_RATE = 1 / 100 -- Regenerate this fraction of MaxHealth per second.
local REGEN_STEP = 1 -- Wait this long between each regeneration step.

--------------------------------------------------------------------------------

local Character = script.Parent
local Humanoid = Character:WaitForChild("Humanoid")

--------------------------------------------------------------------------------

while true do
	while Humanoid.Health < Humanoid.MaxHealth and Humanoid.Health > 0 and Humanoid:GetState() ~= Enum.HumanoidStateType.Dead do
		local dt = wait(REGEN_STEP)
		local dh = dt * REGEN_RATE * Humanoid.MaxHealth
		Humanoid.Health = math.min(Humanoid.Health + dh, Humanoid.MaxHealth)
	end
	Humanoid.HealthChanged:Wait()
end
]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[local one = true
script.Parent.ClickDetector.MouseClick:Connect(function()
	if one == true then
		one = nil
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.tre.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(1.5)
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(3, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.two.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(3)
		one = false
	elseif one == false then
		one = nil
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.tre.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(1.5)
		game:GetService("TweenService"):Create(script.Parent.Parent.Block, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.one.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		wait(1)
		one = true
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Lever")
]====]
replacements[ [====[local activ = false
local light = script.Parent.Parent.Parent.Parent.Grani.LIghts.Back
local offon = true
script.Parent.MouseClick:Connect(function()
	if not activ then
		activ = true
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.two.CFrame}):Play()
		wait(0.5)
		script.Parent.Parent.clik:Play()
		
		light.Model1.Part.LightBeamFX.Enabled = not offon
		light.Model1.Part.PointLight.Enabled = not offon
		light.Model1.Part.SpotLight.Enabled = not offon
		light.Model1.Part["green stuff?"]["GreenPoison "].Enabled = not offon
		light.Model1.Part["green stuff?"].MatGreenPoison.Enabled = not offon
		light.Model1.Part["green stuff?"].Shine.Enabled = not offon
		if offon then
			light.Model1.Part.Material = Enum.Material.Glass
		else
			light.Model1.Part.Material = Enum.Material.Neon
		end
		
		light.Model2.Part.LightBeamFX.Enabled = not offon
		light.Model2.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model2.Part.Material = Enum.Material.Glass
		else
			light.Model2.Part.Material = Enum.Material.Neon
		end
		
		wait(1)
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.one.CFrame}):Play()
		wait(1)
		offon = not offon
		activ = false
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Button","Back")
]====]
replacements[ [====[-- Made by ScriptedMikeey, a2x#4440

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local camera = game.Workspace.CurrentCamera

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Configuration = require(game.ReplicatedStorage:WaitForChild("Configuration"))

if Configuration.WalkAnimationId ~= nil then
	character.Animate.walk.WalkAnim.AnimationId = "rbxassetid://"..Configuration.WalkAnimationId
end

if Configuration.RunAnimationId ~= nil then
	character.Animate.run.RunAnim.AnimationId = "rbxassetid://"..Configuration.RunAnimationId
end


function IsWalking()
	if humanoid.MoveDirection.Magnitude > 0 then
		return true
	else
		return false
	end
end


function Walk()
	script.Parent.RemoteEvent:FireServer(false)
end

function Run()
	script.Parent.RemoteEvent:FireServer(true)
end


UIS.InputBegan:Connect(function(key, proccess)
	if key.KeyCode == Configuration.RunKey then
		if IsWalking() and character.ScriptRunZ.Script.speed.Value >= 10 then
			Run()
		end
	end
end)

UIS.InputEnded:Connect(function(key, proccess)
	if key.KeyCode == Configuration.RunKey then
		Walk()
	end
end)

player.PlayerGui.Button.Shift.MouseButton1Down:Connect(function()
	if IsWalking() and character.ScriptRunZ.Script.speed.Value >= 10 then
		Run()
	end
end)

player.PlayerGui.Button.Shift.MouseButton1Up:Connect(function()
	Walk()
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if IsWalking() == false then
		Walk()
	end
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[local Tool = script.Parent
local TweenService = game:GetService("TweenService")
local camera = game.Workspace.CurrentCamera
enabled = true




function onActivated()
	if not enabled  then
		return
	end

	enabled = false
	Tool.GripForward = Vector3.new(0,-.759,-.651)
	Tool.GripPos = Vector3.new(1.5,-.5,.3)
	Tool.GripRight = Vector3.new(1,0,0)
	Tool.GripUp = Vector3.new(0,.651,-.759)


	local sound = Tool.Handle.DrinkSound
	local h = Tool.Parent:FindFirstChild("Humanoid")

	if (h ~= nil) then
		sound.Parent = Tool.Parent
		sound:Play()
		local RunZ =  Tool.Parent:FindFirstChild("ScriptRunZ")
		RunZ.speed.Value += 30
		RunZ.view.Value += 15
		RunZ.Script.time.Value = 150
		Tool.Parent.ScriptRunZ.kg.Value  -= 1
	end
	script.Parent:Destroy()
	
end
	



script.Parent.Activated:connect(onActivated)

]====] ] = [====[local Tool = script.Parent
local TweenService = game:GetService("TweenService")
local camera = game.Workspace.CurrentCamera
enabled = true




function onActivated()
	if not enabled  then
		return
	end

	enabled = false
	Tool.GripForward = Vector3.new(0,-.759,-.651)
	Tool.GripPos = Vector3.new(1.5,-.5,.3)
	Tool.GripRight = Vector3.new(1,0,0)
	Tool.GripUp = Vector3.new(0,.651,-.759)


	local sound = Tool.Handle.DrinkSound
	local h = Tool.Parent:FindFirstChild("Humanoid")

	if (h ~= nil) then
		sound.Parent = Tool.Parent
		sound:Play()
		Tool.Parent:SetAttribute("RR_SpeedBoostUntil",workspace:GetServerTimeNow()+15)
	end
	script.Parent:Destroy()
	
end
	



script.Parent.Activated:connect(onActivated)

]====]
replacements[ [====[--------------------- TEMPLATE ASSAULT RIFLE WEAPON ---------------------------
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- MAGIC NUMBERS ABOUT THE TOOL -----
-- How much damage a bullet does
local Damage = 10
-- How many times per second the gun can fire
local FireRate = 1 / 1.33
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 200
-- In radians the minimum accuracy penalty
local MinSpread = 0.05
-- In radian the maximum accuracy penalty
local MaxSpread = 0.1
-- Number of bullets in a clip
local ClipSize = 7
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.shotgun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = 0.0133
-- Time it takes to reload weapon
local ReloadTime = 4
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil

local RecoilAnim
local RecoilTrack = nil

local IconURL = Tool.TextureId  -- URL to the weapon icon asset

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()

-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.PumpSound:Play()
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
			end
			if MyMouse then
				for i = 1,12 do -- Shotgun effect :P
					local targetPoint = MyMouse.Hit.p
					local shootDirection = (targetPoint - Handle.Position).unit
					-- Adjust the shoot direction randomly off by a little bit to account for recoil
					shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread) * shootDirection
					local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
					local bullet
					-- Create a bullet here
					if hitObject then
						bullet = CreateBullet(bulletPos)
					end
					if hitObject and hitObject.Parent then
						local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
						if hitHumanoid then
							local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
							if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							elseif not hitPlayer then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							end
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			Handle.PumpSound:Play()
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		IsShooting = false
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end

function OnKeyDown(key)
	if string.lower(key) == 'r' then
		Reload()
	end
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		Reload()
	end)
end


function OnEquipped(mouse)
	Handle.EquipSound:Play()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end

	if MyMouse then
		-- Disable mouse icon
		MyMouse.Icon = "http://www.roblox.com/asset/?id=18662154"
		MyMouse.Button1Down:connect(OnMouseDown)
		MyMouse.Button1Up:connect(OnMouseUp)
		MyMouse.KeyDown:connect(OnKeyDown)
	end
end


-- Unequip logic here
function OnUnequipped()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui.Parent = nil
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end]====] ] = [====[local inputCleanup
--------------------- TEMPLATE ASSAULT RIFLE WEAPON ---------------------------
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- MAGIC NUMBERS ABOUT THE TOOL -----
-- How much damage a bullet does
local Damage = 10
-- How many times per second the gun can fire
local FireRate = 1 / 1.33
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 200
-- In radians the minimum accuracy penalty
local MinSpread = 0.05
-- In radian the maximum accuracy penalty
local MaxSpread = 0.1
-- Number of bullets in a clip
local ClipSize = 7
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.shotgun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = 0.0133
-- Time it takes to reload weapon
local ReloadTime = 4
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil

local RecoilAnim
local RecoilTrack = nil

local IconURL = Tool.TextureId  -- URL to the weapon icon asset

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()

-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.PumpSound:Play()
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
			end
			if MyMouse then
				for i = 1,12 do -- Shotgun effect :P
					local targetPoint = MyMouse.Hit.p
					local shootDirection = (targetPoint - Handle.Position).unit
					-- Adjust the shoot direction randomly off by a little bit to account for recoil
					shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread) * shootDirection
					local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
					local bullet
					-- Create a bullet here
					if hitObject then
						bullet = CreateBullet(bulletPos)
					end
					if hitObject and hitObject.Parent then
						local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
						if hitHumanoid then
							local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
							if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							elseif not hitPlayer then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							end
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			Handle.PumpSound:Play()
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		IsShooting = false
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end




function OnEquipped(mouse)
	Handle.EquipSound:Play()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end

if inputCleanup then inputCleanup() end
inputCleanup = require(game.ReplicatedStorage.RuRails.WeaponInput).Bind(Tool,MyMouse,OnMouseDown,OnMouseUp,Reload)
end


-- Unequip logic here
function OnUnequipped()
	if inputCleanup then inputCleanup(); inputCleanup=nil end
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui:Destroy()
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end]====]
replacements[ [====[аlocal speedValue = script.Parent.Parent.Parent.Parent.Speed
local needle = script.Parent
local maxSpeed = 120
local minAngle = math.rad(-60)   -- угол стрелки на 0 км/ч
local maxAngle = math.rad(240)   -- угол стрелки на 120 км/ч

-- Настройки анимации
local responseSpeed = 4           -- скорость реакции стрелки
local overshootFactor = 0.15      -- подпрыгивание при ускорении
local shakeFactor = 0.02          -- тряска при торможении
local nonlinearPower = 1.5        -- сила нелинейности (1 = линейно, >1 = низкие скорости медленнее)

-- Состояние стрелки
local currentAngle = maxAngle       -- стартуем с максимального угла для обратного вращения
local targetAngle = maxAngle
local previousSpeed = speedValue.Value
local shakeOffset = 0

-- Функция нелинейного расчета угла
local function nonlinearRatio(speed)
	local ratio = math.clamp(speed / maxSpeed, 0, 1)
	return ratio ^ nonlinearPower
end

-- Обновление целевого угла (обратное вращение)
local function updateTargetAngle(speed)
	local ratio = nonlinearRatio(speed)
	-- Обратное движение: при speed=0 → maxAngle, при speed=max → minAngle
	targetAngle = maxAngle - (maxAngle - minAngle) * ratio
end

-- Подписка на изменение скорости
speedValue.Changed:Connect(updateTargetAngle)
updateTargetAngle(speedValue.Value)

-- Главный цикл обновления стрелки
spawn(function()
	while true do
		local dt = wait(0.03) -- ~30 FPS

		-- Разница между текущим и целевым углом
		local diff = targetAngle - currentAngle

		-- Подпрыгивание при ускорении
		local overshoot = (diff / (maxAngle - minAngle)) * overshootFactor

		-- Тряска при торможении
		if previousSpeed > speedValue.Value then
			shakeOffset = math.sin(tick() * 50) * shakeFactor * math.abs(previousSpeed - speedValue.Value) / maxSpeed
		else
			shakeOffset = 0
		end

		-- Плавное движение стрелки с инерцией
		currentAngle = currentAngle + diff * math.clamp(dt * responseSpeed, 0, 1) + overshoot + shakeOffset

		-- Применяем поворот относительно родителя спидометра
		needle.CFrame = needle.Parent.Parent.CFrame * CFrame.Angles(currentAngle, 0, 0)

		previousSpeed = speedValue.Value
	end
end)

]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindGauge(script,"Speed")
]====]
replacements[ [====[-- Created by Quenty (@Quenty, follow me on twitter).
-- Should work with only ONE copy, seamlessly with weapons, trains, et cetera.
-- Parts should be ANCHORED before use. It will, however, store relatives values and so when tools are reparented, it'll fix them.

--[[ INSTRUCTIONS
- Place in the model
- Make sure model is anchored
- That's it. It will weld the model and all children. 

THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 
THIS SCRIPT SHOULD BE USED ONLY BY ITSELF. THE MODEL SHOULD BE ANCHORED. 

This script is designed to be used is a regular script. In a local script it will weld, but it will not attempt to handle ancestory changes. 
]]

--[[ DOCUMENTATION
- Will work in tools. If ran more than once it will not create more than one weld.  This is especially useful for tools that are dropped and then picked up again.
- Will work in PBS servers
- Will work as long as it starts out with the part anchored
- Stores the relative CFrame as a CFrame value
- Takes careful measure to reduce lag by not having a joint set off or affected by the parts offset from origin
- Utilizes a recursive algorith to find all parts in the model
- Will reweld on script reparent if the script is initially parented to a tool.
- Welds as fast as possible
]]

-- qPerfectionWeld.lua
-- Created 10/6/2014
-- Author: Quenty
-- Version 1.0.3

-- Updated 10/14/2014 - Updated to 1.0.1
--- Bug fix with existing ROBLOX welds ? Repro by asimo3089

-- Updated 10/14/2014 - Updated to 1.0.2
--- Fixed bug fix. 

-- Updated 10/14/2014 - Updated to 1.0.3
--- Now handles joints semi-acceptably. May be rather hacky with some joints. :/

local NEVER_BREAK_JOINTS = true -- If you set this to true it will never break joints (this can create some welding issues, but can save stuff like hinges).


local function CallOnChildren(Instance, FunctionToCall)
	-- Calls a function on each of the children of a certain object, using recursion.  

	FunctionToCall(Instance)

	for _, Child in next, Instance:GetChildren() do
		CallOnChildren(Child, FunctionToCall)
	end
end

local function GetNearestParent(Instance, ClassName)
	-- Returns the nearest parent of a certain class, or returns nil

	local Ancestor = Instance
	repeat
		Ancestor = Ancestor.Parent
		if Ancestor == nil then
			return nil
		end
	until Ancestor:IsA(ClassName)

	return Ancestor
end

local function GetBricks(StartInstance)
	local List = {}

	-- if StartInstance:IsA("BasePart") then
	-- 	List[#List+1] = StartInstance
	-- end

	CallOnChildren(StartInstance, function(Item)
		if Item:IsA("BasePart") then
			List[#List+1] = Item;
		end
	end)

	return List
end

local function Modify(Instance, Values)
	-- Modifies an Instance by using a table.  

	assert(type(Values) == "table", "Values is not a table");

	for Index, Value in next, Values do
		if type(Index) == "number" then
			Value.Parent = Instance
		else
			Instance[Index] = Value
		end
	end
	return Instance
end

local function Make(ClassType, Properties)
	-- Using a syntax hack to create a nice way to Make new items.  

	return Modify(Instance.new(ClassType), Properties)
end

local Surfaces = {"TopSurface", "BottomSurface", "LeftSurface", "RightSurface", "FrontSurface", "BackSurface"}
local HingSurfaces = {"Hinge", "Motor", "SteppingMotor"}

local function HasWheelJoint(Part)
	for _, SurfaceName in pairs(Surfaces) do
		for _, HingSurfaceName in pairs(HingSurfaces) do
			if Part[SurfaceName].Name == HingSurfaceName then
				return true
			end
		end
	end
	
	return false
end

local function ShouldBreakJoints(Part)
	--- We do not want to break joints of wheels/hinges. This takes the utmost care to not do this. There are
	--  definitely some edge cases. 

	if NEVER_BREAK_JOINTS then
		return false
	end
	
	if HasWheelJoint(Part) then
		return false
	end
	
	local Connected = Part:GetConnectedParts()
	
	if #Connected == 1 then
		return false
	end
	
	for _, Item in pairs(Connected) do
		if HasWheelJoint(Item) then
			return false
		elseif not Item:IsDescendantOf(script.Parent) then
			return false
		end
	end
	
	return true
end

local function WeldTogether(Part0, Part1, JointType, WeldParent)
	--- Weld's 2 parts together
	-- @param Part0 The first part
	-- @param Part1 The second part (Dependent part most of the time).
	-- @param [JointType] The type of joint. Defaults to weld.
	-- @param [WeldParent] Parent of the weld, Defaults to Part0 (so GC is better).
	-- @return The weld created.

	JointType = JointType or "Weld"
	local RelativeValue = Part1:FindFirstChild("qRelativeCFrameWeldValue")
	
	local NewWeld = Part1:FindFirstChild("qCFrameWeldThingy") or Instance.new(JointType)
	Modify(NewWeld, {
		Name = "qCFrameWeldThingy";
		Part0  = Part0;
		Part1  = Part1;
		C0     = CFrame.new();--Part0.CFrame:inverse();
		C1     = RelativeValue and RelativeValue.Value or Part1.CFrame:toObjectSpace(Part0.CFrame); --Part1.CFrame:inverse() * Part0.CFrame;-- Part1.CFrame:inverse();
		Parent = Part1;
	})

	if not RelativeValue then
		RelativeValue = Make("CFrameValue", {
			Parent     = Part1;
			Name       = "qRelativeCFrameWeldValue";
			Archivable = true;
			Value      = NewWeld.C1;
		})
	end

	return NewWeld
end

local function WeldParts(Parts, MainPart, JointType, DoNotUnanchor)
	for _, Part in pairs(Parts) do
		if ShouldBreakJoints(Part) then
			Part:BreakJoints()
		end
	end

	for _, Part in pairs(Parts) do
		if Part ~= MainPart then
			-- Не трогаем дверь и петлю
			if not (Part.Parent.Name == "RightDoor" or Part.Parent.Name == "LeftDoor" or Part.Parent.Name == "SpeedS" or Part.Parent.Name == "FuelS" or Part.Parent.Name == "pullS" or Part.Parent.Name == "Ss" or Part.Parent.Name == "bution") then
				WeldTogether(MainPart, Part, JointType, MainPart)
			end
		end
	end

	if not DoNotUnanchor then
		for _, Part in pairs(Parts) do
			if not (Part.Parent.Name == "RightDoor" or Part.Parent.Name == "LeftDoor" or Part.Parent.Name == "SpeedS" or Part.Parent.Name == "FuelS" or Part.Parent.Name == "pullS" or Part.Parent.Name == "Ss" or Part.Parent.Name == "bution") then
				Part.Anchored = false
			end
		end
		MainPart.Anchored = false
	end
end

local function PerfectionWeld()	
	local Tool = GetNearestParent(script, "Tool")

	local Parts = GetBricks(script.Parent)
	local PrimaryPart = Tool and Tool:FindFirstChild("Handle") and Tool.Handle:IsA("BasePart") and Tool.Handle or script.Parent:IsA("Model") and script.Parent.PrimaryPart or Parts[1]

	if PrimaryPart then
		WeldParts(Parts, PrimaryPart, "Weld", false)
	else
		warn("qWeld - Unable to weld part")
	end
	
	return Tool
end

local Tool = PerfectionWeld()


if Tool and script.ClassName == "Script" then
	--- Don't bother with local scripts

	script.Parent.AncestryChanged:connect(function()
		PerfectionWeld()
	end)
end

-- Created by Quenty (@Quenty, follow me on twitter).
]====] ] = [====[require(game.ServerScriptService.RuRails.Train).Register(script)
]====]
replacements[ [====[-- Скрипт внутрь NPC (R15)
local npc = script.Parent
local humanoid = npc:FindFirstChildOfClass("Humanoid")
if not humanoid then return end

-- Функция для создания шарнира
local function makeSocket(part0, part1, c0, c1)
	if not (part0 and part1) then return end

	local att0 = Instance.new("Attachment")
	att0.CFrame = c0 or CFrame.new()
	att0.Parent = part0

	local att1 = Instance.new("Attachment")
	att1.CFrame = c1 or CFrame.new()
	att1.Parent = part1

	local socket = Instance.new("BallSocketConstraint")
	socket.Attachment0 = att0
	socket.Attachment1 = att1
	socket.Parent = part0

	socket.LimitsEnabled = true
	socket.UpperAngle = 45
	socket.TwistLimitsEnabled = true
	socket.TwistLowerAngle = -45
	socket.TwistUpperAngle = 45
end

-- Создаём рэгдолл
local function ragdollifyR15(character)
	-- Удаляем Motor6D

	-- Соединения для R15
	local head = character:FindFirstChild("Head")
	local upperTorso = character:FindFirstChild("UpperTorso")
	local lowerTorso = character:FindFirstChild("LowerTorso")

	local leftUpperArm = character:FindFirstChild("LeftUpperArm")
	local leftLowerArm = character:FindFirstChild("LeftLowerArm")
	local leftHand = character:FindFirstChild("LeftHand")

	local rightUpperArm = character:FindFirstChild("RightUpperArm")
	local rightLowerArm = character:FindFirstChild("RightLowerArm")
	local rightHand = character:FindFirstChild("RightHand")

	local leftUpperLeg = character:FindFirstChild("LeftUpperLeg")
	local leftLowerLeg = character:FindFirstChild("LeftLowerLeg")
	local leftFoot = character:FindFirstChild("LeftFoot")

	local rightUpperLeg = character:FindFirstChild("RightUpperLeg")
	local rightLowerLeg = character:FindFirstChild("RightLowerLeg")
	local rightFoot = character:FindFirstChild("RightFoot")
	


	makeSocket(upperTorso, head, CFrame.new(0, 0.5, 0), CFrame.new(0, -0.5, 0))
	makeSocket(upperTorso, lowerTorso, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(upperTorso, leftUpperArm, CFrame.new(-0.5, 0.4, 0), CFrame.new(0.5, 0.4, 0))
	makeSocket(leftUpperArm, leftLowerArm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(leftLowerArm, leftHand, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(upperTorso, rightUpperArm, CFrame.new(0.5, 0.4, 0), CFrame.new(-0.5, 0.4, 0))
	makeSocket(rightUpperArm, rightLowerArm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(rightLowerArm, rightHand, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(lowerTorso, leftUpperLeg, CFrame.new(-0.3, -0.5, 0), CFrame.new(0.3, 0.5, 0))
	makeSocket(leftUpperLeg, leftLowerLeg, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(leftLowerLeg, leftFoot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	makeSocket(lowerTorso, rightUpperLeg, CFrame.new(0.3, -0.5, 0), CFrame.new(-0.3, 0.5, 0))
	makeSocket(rightUpperLeg, rightLowerLeg, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))
	makeSocket(rightLowerLeg, rightFoot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.5, 0))

	-- Физика
	for _, part in pairs(character:GetChildren()) do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CanCollide = true
		end
	end

	-- Добавляем BoolValue "IsCorpse"
	if not character:FindFirstChild("IsCorpse") then
		local corpseFlag = Instance.new("BoolValue")
		corpseFlag.Name = "IsCorpse"
		corpseFlag.Value = true
		corpseFlag.Parent = character
	end
	if character:FindFirstChild("Broken bottle") then
		local bulka = game.ReplicatedStorage.Models.Tools["Broken bottle"]:Clone()
		bulka.Handle.CFrame = character["Broken bottle"].Handle.CFrame
		bulka.Parent = workspace
		character["Broken bottle"]:Destroy()
	end
	-- Убираем аниматор и сам Humanoid (чтобы Roblox не ресетил позу и не удалял модель)
	if humanoid:FindFirstChild("Animator") then
		humanoid.Animator:Destroy()
		humanoid.HumanoidDescription:Destroy()
		humanoid.Status:Destroy()
		humanoid.HeadScale:Destroy()
		humanoid.BodyWidthScale:Destroy()
		humanoid.BodyTypeScale:Destroy()
		humanoid.BodyProportionScale:Destroy()
		humanoid.BodyHeightScale:Destroy()
		humanoid.BodyDepthScale:Destroy()
	end
	task.wait(0.1)
	for _, motor in pairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") then
			if motor.Name ~= "HandleSSS" then
				motor:Destroy()
			end
		end
	end
end

-- Событие смерти
humanoid.Died:Connect(function()
	task.wait(0.1)

	if npc:FindFirstChild("Animate") then npc.Animate:Destroy() end
	if npc:FindFirstChild("Follow") then npc.Follow:Destroy() end
	if npc:FindFirstChild("Health") then npc.Health:Destroy() end
	if npc:FindFirstChild("UpperTorso") and npc.UpperTorso:FindFirstChild("Attack") then
		npc.UpperTorso.Attack:Destroy()
	end

	ragdollifyR15(npc)

	-- труп можно удалять вручную через Debris, если нужно:
	-- game:GetService("Debris"):AddItem(npc, 30)
end)
]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[-----------------
--| Constants |--
-----------------

local GRAVITY_ACCELERATION = workspace.Gravity

local RELOAD_TIME = 3 -- Seconds until tool can be used again
local ROCKET_SPEED = 60 -- Speed of the projectile

local MISSILE_MESH_ID = 'http://www.roblox.com/asset/?id=2251534'
local MISSILE_MESH_SCALE = Vector3.new(0.35, 0.35, 0.25)
local ROCKET_PART_SIZE = Vector3.new(1.2, 1.2, 3.27)

-----------------
--| Variables |--
-----------------

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')

local MyPlayer

local Tool = script.Parent
local ToolHandle = Tool:WaitForChild("Handle")

local MouseLoc = Tool:WaitForChild("MouseLoc",10)

local RocketScript = script:WaitForChild('Rocket')
local SwooshSound = script:WaitForChild('Swoosh')
local BoomSound = script:WaitForChild('Boom')


local clip = 1
local total = 0


--NOTE: We create the rocket once and then clone it when the player fires
local Rocket = Instance.new('Part') do
	-- Set up the rocket part
	Rocket.Name = 'Rocket'
	Rocket.FormFactor = Enum.FormFactor.Custom --NOTE: This must be done before changing Size
	Rocket.Size = ROCKET_PART_SIZE
	Rocket.CanCollide = false

	-- Add the mesh
	local mesh = Instance.new('SpecialMesh', Rocket)
	mesh.MeshId = MISSILE_MESH_ID
	mesh.Scale = MISSILE_MESH_SCALE

	-- Add fire
	local fire = Instance.new('Fire', Rocket)
	fire.Heat = 5
	fire.Size = 2

	-- Add a force to counteract gravity
	local bodyForce = Instance.new('BodyForce', Rocket)
	bodyForce.Name = 'Antigravity'
	bodyForce.Force = Vector3.new(0, Rocket:GetMass() * GRAVITY_ACCELERATION, 0)

	-- Clone the sounds and set Boom to PlayOnRemove
	local swooshSoundClone = SwooshSound:Clone()
	swooshSoundClone.Parent = Rocket
	local boomSoundClone = BoomSound:Clone()
	boomSoundClone.PlayOnRemove = true
	boomSoundClone.Parent = Rocket

	-- Attach creator tags to the rocket early on
	local creatorTag = Instance.new('ObjectValue', Rocket)
	creatorTag.Value = MyPlayer
	creatorTag.Name = 'creator' --NOTE: Must be called 'creator' for website stats
	local iconTag = Instance.new('StringValue', creatorTag)
	iconTag.Value = Tool.TextureId
	iconTag.Name = 'icon'

	-- Finally, clone the rocket script and enable it
	local rocketScriptClone = RocketScript:Clone()
	rocketScriptClone.Parent = Rocket
	rocketScriptClone.Disabled = false
end

-----------------
--| Functions |--
-----------------

local function OnActivated()
	local myModel = MyPlayer.Character
	if Tool.Enabled and myModel and myModel:FindFirstChildOfClass("Humanoid") and myModel.Humanoid.Health > 0 and clip > 0 then
		Tool.Enabled = false
		
		clip -= 1
		MyPlayer.PlayerGui.WeaponHud.AmmoHud.ClipAmmo.Text = clip
		
		
		local Pos = MouseLoc:InvokeClient(MyPlayer)
		-- Create a clone of Rocket and set its color
		local rocketClone = Rocket:Clone()
		DebrisService:AddItem(rocketClone, 30)
		rocketClone.BrickColor = MyPlayer.TeamColor

		-- Position the rocket clone and launch!
		local spawnPosition = (ToolHandle.CFrame * CFrame.new(5, 0, 0)).p
		rocketClone.CFrame = CFrame.new(spawnPosition, Pos) --NOTE: This must be done before assigning Parent
		rocketClone.Velocity = rocketClone.CFrame.lookVector * ROCKET_SPEED --NOTE: This should be done before assigning Parent
		rocketClone.Parent = workspace
		rocketClone:SetNetworkOwner(nil)

		wait(RELOAD_TIME)

		Tool.Enabled = true
	else
		script.Parent.Handle.Tick:Play()
		MyPlayer.PlayerGui.WeaponHud.Reload.Visible = true
	end
	script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr,event)
		if event == "rec"  then
			Reload()
		end
	end)
end

function Reload()
	if clip == 0 and MyPlayer.Arm.rocketlauncher.Value > 0 then
		script.Parent.Handle.Reload:Play()
		MyPlayer.Arm.rocketlauncher.Value -= 1
		total = MyPlayer.Arm.rocketlauncher.Value
		clip += 1
		MyPlayer.PlayerGui.WeaponHud.AmmoHud.TotalAmmo.Text = total
		MyPlayer.PlayerGui.WeaponHud.AmmoHud.ClipAmmo.Text = clip
		MyPlayer.PlayerGui.WeaponHud.Reload.Visible = false
	end
end

function OnEquipped(mouse)
	MyPlayer = PlayersService:GetPlayerFromCharacter(Tool.Parent)
	script.Parent.Handle.EquipSound:Play()
	local hub = script.Parent.WeaponHud:Clone()
	hub.Parent = MyPlayer.PlayerGui
	total = MyPlayer.Arm.rocketlauncher.Value
	hub.AmmoHud.TotalAmmo.Text = total
	hub.AmmoHud.ClipAmmo.Text = clip
end

function OnUnEquipped()
	MyPlayer.PlayerGui.WeaponHud:Destroy()
end
--------------------
--| Script Logic |--
--------------------

Tool.Equipped:Connect(OnEquipped)
Tool.Activated:Connect(OnActivated)
Tool.Unequipped:Connect(OnUnEquipped)
]====] ] = [====[-----------------
--| Constants |--
-----------------

local GRAVITY_ACCELERATION = workspace.Gravity

local RELOAD_TIME = 3 -- Seconds until tool can be used again
local ROCKET_SPEED = 60 -- Speed of the projectile

local MISSILE_MESH_ID = 'http://www.roblox.com/asset/?id=2251534'
local MISSILE_MESH_SCALE = Vector3.new(0.35, 0.35, 0.25)
local ROCKET_PART_SIZE = Vector3.new(1.2, 1.2, 3.27)

-----------------
--| Variables |--
-----------------

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')

local MyPlayer

local Tool = script.Parent
local ToolHandle = Tool:WaitForChild("Handle")

local MouseLoc = Tool:WaitForChild("MouseLoc",10)

local RocketScript = script:WaitForChild('Rocket')
local SwooshSound = script:WaitForChild('Swoosh')
local BoomSound = script:WaitForChild('Boom')


local clip = 1
local total = 0


--NOTE: We create the rocket once and then clone it when the player fires
local Rocket = Instance.new('Part') do
	-- Set up the rocket part
	Rocket.Name = 'Rocket'
	Rocket.FormFactor = Enum.FormFactor.Custom --NOTE: This must be done before changing Size
	Rocket.Size = ROCKET_PART_SIZE
	Rocket.CanCollide = false

	-- Add the mesh
	local mesh = Instance.new('SpecialMesh', Rocket)
	mesh.MeshId = MISSILE_MESH_ID
	mesh.Scale = MISSILE_MESH_SCALE

	-- Add fire
	local fire = Instance.new('Fire', Rocket)
	fire.Heat = 5
	fire.Size = 2

	-- Add a force to counteract gravity
	local bodyForce = Instance.new('BodyForce', Rocket)
	bodyForce.Name = 'Antigravity'
	bodyForce.Force = Vector3.new(0, Rocket:GetMass() * GRAVITY_ACCELERATION, 0)

	-- Clone the sounds and set Boom to PlayOnRemove
	local swooshSoundClone = SwooshSound:Clone()
	swooshSoundClone.Parent = Rocket
	local boomSoundClone = BoomSound:Clone()
	boomSoundClone.PlayOnRemove = true
	boomSoundClone.Parent = Rocket

	-- Attach creator tags to the rocket early on
	local creatorTag = Instance.new('ObjectValue', Rocket)
	creatorTag.Value = MyPlayer
	creatorTag.Name = 'creator' --NOTE: Must be called 'creator' for website stats
	local iconTag = Instance.new('StringValue', creatorTag)
	iconTag.Value = Tool.TextureId
	iconTag.Name = 'icon'

	-- Finally, clone the rocket script and enable it
	local rocketScriptClone = RocketScript:Clone()
	rocketScriptClone.Parent = Rocket
	rocketScriptClone.Disabled = false
end

-----------------
--| Functions |--
-----------------

local function OnActivated()
	local myModel = MyPlayer.Character
	if Tool.Enabled and myModel and myModel:FindFirstChildOfClass("Humanoid") and myModel.Humanoid.Health > 0 and clip > 0 then
		Tool.Enabled = false
		
		clip -= 1
		MyPlayer.PlayerGui.WeaponHud.AmmoHud.ClipAmmo.Text = clip
		
		
		local Pos = MouseLoc:InvokeClient(MyPlayer)
		-- Create a clone of Rocket and set its color
		local rocketClone = Rocket:Clone()
		DebrisService:AddItem(rocketClone, 30)
		rocketClone.BrickColor = MyPlayer.TeamColor

		-- Position the rocket clone and launch!
		local spawnPosition = (ToolHandle.CFrame * CFrame.new(5, 0, 0)).p
		rocketClone.CFrame = CFrame.new(spawnPosition, Pos) --NOTE: This must be done before assigning Parent
		rocketClone.Velocity = rocketClone.CFrame.lookVector * ROCKET_SPEED --NOTE: This should be done before assigning Parent
		rocketClone.Parent = workspace
		rocketClone:SetNetworkOwner(nil)

		wait(RELOAD_TIME)

		Tool.Enabled = true
	else
		script.Parent.Handle.Tick:Play()
		MyPlayer.PlayerGui.WeaponHud.Reload.Visible = true
	end

end

function Reload()
	if clip == 0 and MyPlayer.Arm.rocketlauncher.Value > 0 then
		script.Parent.Handle.Reload:Play()
		MyPlayer.Arm.rocketlauncher.Value -= 1
		total = MyPlayer.Arm.rocketlauncher.Value
		clip += 1
		MyPlayer.PlayerGui.WeaponHud.AmmoHud.TotalAmmo.Text = total
		MyPlayer.PlayerGui.WeaponHud.AmmoHud.ClipAmmo.Text = clip
		MyPlayer.PlayerGui.WeaponHud.Reload.Visible = false
	end
end

function OnEquipped(mouse)
	MyPlayer = PlayersService:GetPlayerFromCharacter(Tool.Parent)
	script.Parent.Handle.EquipSound:Play()
	local hub = script.Parent.WeaponHud:Clone()
	hub.Parent = MyPlayer.PlayerGui
	total = MyPlayer.Arm.rocketlauncher.Value
	hub.AmmoHud.TotalAmmo.Text = total
	hub.AmmoHud.ClipAmmo.Text = clip
end

function OnUnEquipped()
	MyPlayer.PlayerGui.WeaponHud:Destroy()
end
--------------------
--| Script Logic |--
--------------------

Tool.Equipped:Connect(OnEquipped)
Tool.Activated:Connect(OnActivated)
Tool.Unequipped:Connect(OnUnEquipped)

Tool.RemoteEvent.OnServerEvent:Connect(function(player,event)
	if event == "rec" and Tool.Parent == player.Character then Reload() end
end)
]====]
replacements[ [====[local activ = false
local light = script.Parent.Parent.Parent.Parent.Grani.LIghts.Front
local offon = true
script.Parent.MouseClick:Connect(function()
	if not activ then
		activ = true
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.two.CFrame}):Play()
		wait(0.5)
		script.Parent.Parent.clik:Play()

		light.Model1.Part.LightBeamFX.Enabled = not offon
		light.Model1.Part.SpotLight.Enabled = not offon
		light.Model1.Part["green stuff?"]["GreenPoison "].Enabled = not offon
		light.Model1.Part["green stuff?"].MatGreenPoison.Enabled = not offon
		light.Model1.Part["green stuff?"].Shine.Enabled = not offon
		if offon then
			light.Model1.Part.Material = Enum.Material.Glass
		else
			light.Model1.Part.Material = Enum.Material.Neon
		end

		light.Model2.Part.LightBeamFX.Enabled = not offon
		light.Model2.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model2.Part.Material = Enum.Material.Glass
		else
			light.Model2.Part.Material = Enum.Material.Neon
		end

		light.Model3.Part.LightBeamFX.Enabled = not offon
		light.Model3.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model3.Part.Material = Enum.Material.Glass
		else
			light.Model3.Part.Material = Enum.Material.Neon
		end
		
		light.Model4.Part.LightBeamFX.Enabled = not offon
		light.Model4.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model4.Part.Material = Enum.Material.Glass
		else
			light.Model4.Part.Material = Enum.Material.Neon
		end
		
		light.Model5.Part.LightBeamFX.Enabled = not offon
		light.Model5.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model5.Part.Material = Enum.Material.Glass
		else
			light.Model5.Part.Material = Enum.Material.Neon
		end
		
		light.Model6.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model6.Part.Material = Enum.Material.Glass
		else
			light.Model6.Part.Material = Enum.Material.Neon
		end
		
		light.Model7.Part.PointLight.Enabled = not offon
		light.Model7.Part.SpotLight.Enabled = not offon
		if offon then
			light.Model7.Part.Material = Enum.Material.Glass
		else
			light.Model7.Part.Material = Enum.Material.Neon
		end
		
		light.Lamp.Part.PointLight.Enabled = not offon
		if offon then
			light.Lamp.Part.Material = Enum.Material.Glass
		else
			light.Lamp.Part.Material = Enum.Material.Neon
		end
		wait(1)
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.one.CFrame}):Play()
		wait(1)
		offon = not offon
		activ = false
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Button","Front")
]====]
replacements[ [====[script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr)
	local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(script.Parent.Name):Clone()
	tool.Parent = workspace
	tool.Handle.Position = script.Parent.Handle.Position
	script.Parent.Power.Parent = tool
	script.Parent:Destroy()
	plr.Character.ScriptRunZ.kg.Value -= 1
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[function MoveCF(Part,Pos)
	for _, child in ipairs(Part:GetDescendants()) do
		if child.ClassName == "BasePart" or child.ClassName == "Part" or child.ClassName == "UnionOperation"  or child.ClassName == "MeshPart" or child.ClassName == "WedgePart" or child.ClassName == "CornerWedgePart" or child.ClassName == "SpherePart" or child.ClassName == "CylinderPart" then
			child.CFrame = child.CFrame + Pos
		end
	end
end


script.Parent.Touched:Connect(function(hit)
	if hit.Parent.Name == "WoodenChair" or hit.Parent.Name == "Battery" or hit.Parent.Name == "Small Table" or hit.Parent.Name == "Old Table" or hit.Parent.Name == "Chair" or hit.Parent.Name == "Gramophone" then
		hit.Parent:Destroy()
		local clone = game.ReplicatedStorage.Models.Tools["Сanister"]:Clone()
		
		local pivot = clone:GetPivot() -- получаем текущий центр модели
		local target = CFrame.new(script.Parent.Parent.drop.Position)
		clone:PivotTo(target) -- перемещаем модель в точку
		
		local primary = clone.Handle
		-- включаем физику
		primary.Anchored = false

		-- вектор выброса (например, вверх и вперёд)
		local dir = script.Parent.Parent.drop.CFrame.LookVector + (script.Parent.Parent.drop.CFrame.LookVector - script.Parent.Parent.pos.CFrame.LookVector).Unit
		local force = dir * 200 -- сила броска
		clone.Parent = workspace
		script.Parent.Parent["Ore Compressor"].F1.Fire.Enabled = true
		script.Parent.Parent["Ore Compressor"].F2.Fire.Enabled = true
		
		script.Parent.Parent.drop.Fire:Play()
		-- применяем импульс
		primary:ApplyImpulse(force * 10)
		wait(1)
		script.Parent.Parent["Ore Compressor"].F1.Fire.Enabled = false
		script.Parent.Parent["Ore Compressor"].F2.Fire.Enabled = false
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Recycler).Bind(script.Parent)
]====]
replacements[ [====[local Tool = script.Parent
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
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[while wait(0.1) do
	if 	script.run.Value == false then
		if script.time.Value > 0 then
			script.time.Value -= 1
		else
			script.Parent.view.Value = 70
			script.Parent.speed.Value = 16
		end
		if script.speed.Value < 100 then
			script.speed.Value += 1
		end
	elseif script.time.Value <= 0 then
	
		if script.speed.Value > 0 then
			script.speed.Value -= 1
		else
			script.Parent.view.Value = 70
			script.Parent.speed.Value = 16
			script.run.Value = false
		end
	end
end]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[--[[
	Written by meow_pizza
	Last modified: 2019-10-15
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ragdoll = require(script:WaitForChild("Ragdoll"))
local Maid = require(script:WaitForChild("Maid"))

local function getValueFromConfig(name)
	local configuration = script.Parent:WaitForChild("Configuration")
	local valueObject = configuration and configuration:FindFirstChild(name)
	return valueObject and valueObject.Value
end

--[[
	Configuration
]]

-- Attack configuration
local ATTACK_MODE = getValueFromConfig("AttackMode")
local ATTACK_RADIUS = getValueFromConfig("AttackRadius")
local ATTACK_DAMAGE = getValueFromConfig("AttackDamage")
local ATTACK_DELAY = getValueFromConfig("AttackDelay")
local RELOAD_DELAY = getValueFromConfig("ReloadDelay")
local CLIP_CAPACITY = getValueFromConfig("ClipCapacity")

-- Patrol configuration
local PATROL_ENABLED = getValueFromConfig("PatrolEnabled")
local PATROL_RADIUS = getValueFromConfig("PatrolRadius")

-- Etc
local DESTROY_ON_DEATH = getValueFromConfig("DestroyOnDeath")
local RAGDOLL_ENABLED = getValueFromConfig("RagdollEnabled")

local DEATH_DESTROY_DELAY = 5
local PATROL_WALKSPEED = 16
local MIN_REPOSITION_TIME = 2
local MAX_REPOSITION_TIME = 10
local MAX_PARTS_PER_HEARTBEAT = 50
local SEARCH_DELAY = 1

--[[
	Instance references
]]

local maid = Maid.new()
maid.instance = script.Parent

maid.humanoid = maid.instance:WaitForChild("Humanoid")
maid.head = maid.instance:WaitForChild("Head")
maid.humanoidRootPart = maid.instance:FindFirstChild("HumanoidRootPart")
maid.alignOrientation = maid.humanoidRootPart:FindFirstChild("AlignOrientation")

-- Sounds
maid.gunFireSound = maid.instance.Pistol.Handle:FindFirstChild("Fire")
maid.gunRecSound = maid.instance.Pistol.Handle:FindFirstChild("Reload")

--[[
	State
]]

local startPosition = maid.instance.PrimaryPart.Position

-- Attack state
local attacking = false
local searchingForTargets = false

-- Target finding state
local target = nil
local newTarget = nil
local newTargetDistance = nil
local searchIndex = 0
local timeSearchEnded = 0
local searchRegion = nil
local searchParts = nil

--[[
	Instance configuration
]]

-- Create an Attachment in the terrain so the AlignOrientation is world realtive
local worldAttachment = Instance.new("Attachment")
worldAttachment.Name = "SoldierWorldAttachment"
worldAttachment.Parent = Workspace.Terrain

maid.worldAttachment = worldAttachment
maid.humanoidRootPart.AlignOrientation.Attachment1 = worldAttachment

-- Load and configure the animations
local attackIdleAnimation = maid.humanoid:LoadAnimation(maid.instance.Animations.AttackIdleAnimation)
attackIdleAnimation.Looped = true
attackIdleAnimation.Priority = Enum.AnimationPriority.Action
maid.attackIdleAnimation = attackIdleAnimation

local attackAnimation = maid.humanoid:LoadAnimation(maid.instance.Animations.AttackAnimation)
attackAnimation.Looped = false
attackAnimation.Priority = Enum.AnimationPriority.Action
maid.attackAnimation = attackAnimation

local reloadAnimation = maid.humanoid:LoadAnimation(maid.instance.Animations.ReloadAnimation)
reloadAnimation.Looped = false
reloadAnimation.Priority = Enum.AnimationPriority.Action
maid.reloadAnimation = reloadAnimation
--[[
	Helper functions
]]

local random = Random.new()

local function getRandomPointInCircle(centerPosition, circleRadius)
	local radius = math.sqrt(random:NextNumber()) * circleRadius
	local angle = random:NextNumber(0, math.pi * 2)
	local x = centerPosition.X + radius * math.cos(angle)
	local z = centerPosition.Z + radius * math.sin(angle)

	local position = Vector3.new(x, centerPosition.Y, z)

	return position
end

--[[
	Implementation
]]

local function isAlive()
	return maid.humanoid.Health > 0 and maid.humanoid:GetState() ~= Enum.HumanoidStateType.Dead
end

local function destroy()
	maid:destroy()
end

local function patrol()
	while isAlive() do
		if not attacking then
			local position = getRandomPointInCircle(startPosition, PATROL_RADIUS)
			maid.humanoid.WalkSpeed = PATROL_WALKSPEED
			maid.humanoid:MoveTo(position)
		end

		wait(random:NextInteger(MIN_REPOSITION_TIME, MAX_REPOSITION_TIME))
	end
end

local function isInstaceAttackable(targetInstance)
	local targetHumanoid = targetInstance and targetInstance.Parent and targetInstance.Parent:FindFirstChild("Humanoid")
	if not targetHumanoid then
		return false
	end

	-- Determine if they are attackable, depening on the attack mode
	local isEnemy = false
	if ATTACK_MODE == 1 then
		-- Attack characters with the SoldierEnemy tag
		if
			CollectionService:HasTag(targetInstance.Parent, "SoldierEnemy") and
			not CollectionService:HasTag(targetInstance.Parent, "SoldierFriend") then
			isEnemy = true
		end
	elseif ATTACK_MODE == 2 then
		-- Attack all humanoids without the SoldierFriend tag
		if not CollectionService:HasTag(targetInstance.Parent, "SoldierFriend") then
			isEnemy = true
		end
	elseif ATTACK_MODE == 3 then
		-- Attack all humanoids
		isEnemy = true
	end

	local isAttackable = false
	local distance = (maid.humanoidRootPart.Position - targetInstance.Position).Magnitude

	if distance <= ATTACK_RADIUS then
		local ray = Ray.new(
			maid.humanoidRootPart.Position,
			(targetInstance.Parent.HumanoidRootPart.Position - maid.humanoidRootPart.Position).Unit * distance
		)

		local part = Workspace:FindPartOnRayWithIgnoreList(ray, {
			targetInstance.Parent, maid.instance,
		}, false, true)

		if
			isEnemy and
			targetInstance ~= maid.instance and
			targetInstance:IsDescendantOf(Workspace) and
			targetHumanoid.Health > 0 and
			targetHumanoid:GetState() ~= Enum.HumanoidStateType.Dead and
			not part
		then
			isAttackable = true
		end
	end

	return isAttackable
end

local function fireGun()
	-- Do damage to the target
	local targetHunanoid = target.Parent:FindFirstChild("Humanoid")
	targetHunanoid:TakeDamage(ATTACK_DAMAGE)

	-- Play the pistol firing animation
	maid.attackAnimation:Play()

	-- Play the pistol firing sound effect
	maid.gunFireSound:Play()

	-- Muzzle flash
	local firingPositionAttachment = maid.instance.Pistol.Handle.FiringPositionAttachment
	firingPositionAttachment.FireEffect:Emit(10)
	firingPositionAttachment.PointLight.Enabled = true

	wait(0.1)

	firingPositionAttachment.PointLight.Enabled = false
end

local function findTargets()
	-- Do a new search region if we are not already searching through an existing search region
	if not searchingForTargets and tick() - timeSearchEnded >= SEARCH_DELAY then
		searchingForTargets = true

		-- Create a new region
		local centerPosition = maid.humanoidRootPart.Position
		local topCornerPosition = centerPosition + Vector3.new(ATTACK_RADIUS, ATTACK_RADIUS, ATTACK_RADIUS)
		local bottomCornerPosition = centerPosition + Vector3.new(-ATTACK_RADIUS, -ATTACK_RADIUS, -ATTACK_RADIUS)

		searchRegion = Region3.new(bottomCornerPosition, topCornerPosition)
		searchParts = Workspace:FindPartsInRegion3(searchRegion, maid.instance, math.huge)

		newTarget = nil
		newTargetDistance = nil

		-- Reset to defaults
		searchIndex = 1
	end

	if searchingForTargets then
		-- Search through our list of parts and find attackable humanoids
		local checkedParts = 0
		while searchingForTargets and searchIndex <= #searchParts and checkedParts < MAX_PARTS_PER_HEARTBEAT do
			local currentPart = searchParts[searchIndex]
			if currentPart and isInstaceAttackable(currentPart) then
				local character = currentPart.Parent
				local distance = (character.HumanoidRootPart.Position - maid.humanoidRootPart.Position).magnitude

				-- Determine if the charater is the closest
				if character.Name ~= "FSB" and character.Name ~= "Gopota" and character.Name ~= "Grandma" and character.Name ~= "Homeless" and character.Name ~= "Police Officer" then
					if not newTargetDistance or distance < newTargetDistance then
						newTarget = character.HumanoidRootPart
						newTargetDistance = distance
					end
				end
			end

			searchIndex = searchIndex + 1

			checkedParts = checkedParts + 1
		end

		if searchIndex >= #searchParts then
			target = newTarget
			searchingForTargets = false
			timeSearchEnded = tick()
		end
	end
end

local function attack()
	attacking = true

	local originalWalkSpeed = maid.humanoid.WalkSpeed
	maid.humanoid.WalkSpeed = 30

	maid.attackIdleAnimation:Play()

	local shotsFired = 0
	while attacking and isInstaceAttackable(target) and isAlive() do
		fireGun()

		shotsFired = (shotsFired + 1) % CLIP_CAPACITY

		if shotsFired == CLIP_CAPACITY - 1 then
			maid.reloadAnimation:Play()
			script.Parent.Pistol.Handle.Reload:Play()
			wait(RELOAD_DELAY)
		else
			wait(ATTACK_DELAY)
		end
	end

	maid.humanoid.WalkSpeed = originalWalkSpeed

	maid.attackIdleAnimation:Stop()

	attacking = false
end

--[[
	Event functions
]]

local function onHeartbeat()
	if target then
		-- Point towards the enemy
		maid.alignOrientation.Enabled = true
		maid.worldAttachment.CFrame = CFrame.new(maid.humanoidRootPart.Position, target.Position)
	else
		maid.alignOrientation.Enabled = false
	end

	-- Check if the current target no longer exists or is not attackable
	if not target or not isInstaceAttackable(target) then
		findTargets()
	end
end

local function died()
	target = nil
	attacking = false
	newTarget = nil
	searchParts = nil
	searchingForTargets = false

	maid.heartbeatConnection:Disconnect()

	if RAGDOLL_ENABLED then
		Ragdoll(maid.instance, maid.humanoid)
	end

	if DESTROY_ON_DEATH then
		delay(DEATH_DESTROY_DELAY, function()
			destroy()
		end)
	end
end

--[[
	Connections
]]

maid.heartbeatConnection = RunService.Heartbeat:Connect(function()
	onHeartbeat()
end)

maid.diedConnection = maid.humanoid.Died:Connect(function()
	died()
end)

--[[
	Start
]]

if PATROL_ENABLED then
	coroutine.wrap(function()
		patrol()
	end)()
end

coroutine.wrap(function()
	while isAlive() do
		if target and not attacking and isInstaceAttackable(target) then
			attack()
		end

		wait(1)
	end
end)()
]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[--[[
	Written by meow_pizza
	Last modified: 2019-10-15
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ragdoll = require(script:WaitForChild("Ragdoll"))
local Maid = require(script:WaitForChild("Maid"))

local function getValueFromConfig(name)
	local configuration = script.Parent:WaitForChild("Configuration")
	local valueObject = configuration and configuration:FindFirstChild(name)
	return valueObject and valueObject.Value
end

--[[
	Configuration
]]

-- Attack configuration
local ATTACK_MODE = getValueFromConfig("AttackMode")
local ATTACK_RADIUS = getValueFromConfig("AttackRadius")
local ATTACK_DAMAGE = getValueFromConfig("AttackDamage")
local ATTACK_DELAY = getValueFromConfig("AttackDelay")
local RELOAD_DELAY = getValueFromConfig("ReloadDelay")
local CLIP_CAPACITY = getValueFromConfig("ClipCapacity")

-- Patrol configuration
local PATROL_ENABLED = getValueFromConfig("PatrolEnabled")
local PATROL_RADIUS = getValueFromConfig("PatrolRadius")

-- Etc
local DESTROY_ON_DEATH = getValueFromConfig("DestroyOnDeath")
local RAGDOLL_ENABLED = getValueFromConfig("RagdollEnabled")

local DEATH_DESTROY_DELAY = 5
local PATROL_WALKSPEED = 16 
local MIN_REPOSITION_TIME = 2
local MAX_REPOSITION_TIME = 10
local MAX_PARTS_PER_HEARTBEAT = 50
local SEARCH_DELAY = 1

--[[
	Instance references
]]

local maid = Maid.new()
maid.instance = script.Parent

maid.humanoid = maid.instance:WaitForChild("Humanoid")
maid.head = maid.instance:WaitForChild("Head")
maid.humanoidRootPart = maid.instance:FindFirstChild("HumanoidRootPart")
maid.alignOrientation = maid.humanoidRootPart:FindFirstChild("AlignOrientation")

-- Sounds
maid.gunFireSound = maid.instance.Pistol.Handle:FindFirstChild("Fire")

--[[
	State
]]

local startPosition = maid.instance.PrimaryPart.Position

-- Attack state
local attacking = false
local searchingForTargets = false

-- Target finding state
local target = nil
local newTarget = nil
local newTargetDistance = nil
local searchIndex = 0
local timeSearchEnded = 0
local searchRegion = nil
local searchParts = nil

--[[
	Instance configuration
]]

-- Create an Attachment in the terrain so the AlignOrientation is world realtive
local worldAttachment = Instance.new("Attachment")
worldAttachment.Name = "SoldierWorldAttachment"
worldAttachment.Parent = Workspace.Terrain

maid.worldAttachment = worldAttachment
maid.humanoidRootPart.AlignOrientation.Attachment1 = worldAttachment

-- Load and configure the animations
local attackIdleAnimation = maid.humanoid:LoadAnimation(maid.instance.Animations.AttackIdleAnimation)
attackIdleAnimation.Looped = true
attackIdleAnimation.Priority = Enum.AnimationPriority.Action
maid.attackIdleAnimation = attackIdleAnimation

local attackAnimation = maid.humanoid:LoadAnimation(maid.instance.Animations.AttackAnimation)
attackAnimation.Looped = false
attackAnimation.Priority = Enum.AnimationPriority.Action
maid.attackAnimation = attackAnimation

local reloadAnimation = maid.humanoid:LoadAnimation(maid.instance.Animations.ReloadAnimation)
reloadAnimation.Looped = false
reloadAnimation.Priority = Enum.AnimationPriority.Action
maid.reloadAnimation = reloadAnimation
--[[
	Helper functions
]]

local random = Random.new()

local function getRandomPointInCircle(centerPosition, circleRadius)
	local radius = math.sqrt(random:NextNumber()) * circleRadius
	local angle = random:NextNumber(0, math.pi * 2)
	local x = centerPosition.X + radius * math.cos(angle)
	local z = centerPosition.Z + radius * math.sin(angle)

	local position = Vector3.new(x, centerPosition.Y, z)

	return position
end

--[[
	Implementation
]]

local function isAlive()
	return maid.humanoid.Health > 0 and maid.humanoid:GetState() ~= Enum.HumanoidStateType.Dead
end

local function destroy()
	maid:destroy()
end

local function patrol()
	while isAlive() do
		if not attacking then
			local position = getRandomPointInCircle(startPosition, PATROL_RADIUS)
			maid.humanoid.WalkSpeed = PATROL_WALKSPEED
			maid.humanoid:MoveTo(position)
		end

		wait(random:NextInteger(MIN_REPOSITION_TIME, MAX_REPOSITION_TIME))
	end
end

local function isInstaceAttackable(targetInstance)
	local targetHumanoid = targetInstance and targetInstance.Parent and targetInstance.Parent:FindFirstChild("Humanoid")
	if not targetHumanoid then
		return false
	end

	-- Determine if they are attackable, depening on the attack mode
	local isEnemy = false
	if ATTACK_MODE == 1 then
		-- Attack characters with the SoldierEnemy tag
		if
			CollectionService:HasTag(targetInstance.Parent, "SoldierEnemy") and
			not CollectionService:HasTag(targetInstance.Parent, "SoldierFriend") then
			isEnemy = true
		end
	elseif ATTACK_MODE == 2 then
		-- Attack all humanoids without the SoldierFriend tag
		if not CollectionService:HasTag(targetInstance.Parent, "SoldierFriend") then
			isEnemy = true
		end
	elseif ATTACK_MODE == 3 then
		-- Attack all humanoids
		isEnemy = true
	end

	local isAttackable = false
	local distance = (maid.humanoidRootPart.Position - targetInstance.Position).Magnitude

	if distance <= ATTACK_RADIUS then
		local ray = Ray.new(
			maid.humanoidRootPart.Position,
			(targetInstance.Parent.HumanoidRootPart.Position - maid.humanoidRootPart.Position).Unit * distance
		)

		local part = Workspace:FindPartOnRayWithIgnoreList(ray, {
			targetInstance.Parent, maid.instance,
		}, false, true)

		if
			isEnemy and
			targetInstance ~= maid.instance and
			targetInstance:IsDescendantOf(Workspace) and
			targetHumanoid.Health > 0 and
			targetHumanoid:GetState() ~= Enum.HumanoidStateType.Dead and
			not part
		then
			isAttackable = true
		end
	end

	return isAttackable
end

local function fireGun()
	-- Do damage to the target
	local targetHunanoid = target.Parent:FindFirstChild("Humanoid")
	targetHunanoid:TakeDamage(ATTACK_DAMAGE)

	-- Play the pistol firing animation
	maid.attackAnimation:Play()

	-- Play the pistol firing sound effect
	maid.gunFireSound:Play()

	-- Muzzle flash
	local firingPositionAttachment = maid.instance.Pistol.Handle.FiringPositionAttachment
	firingPositionAttachment.FireEffect:Emit(10)
	firingPositionAttachment.PointLight.Enabled = true

	wait(0.1)

	firingPositionAttachment.PointLight.Enabled = false
end

local function findTargets()
	-- Do a new search region if we are not already searching through an existing search region
	if not searchingForTargets and tick() - timeSearchEnded >= SEARCH_DELAY then
		searchingForTargets = true

		-- Create a new region
		local centerPosition = maid.humanoidRootPart.Position
		local topCornerPosition = centerPosition + Vector3.new(ATTACK_RADIUS, ATTACK_RADIUS, ATTACK_RADIUS)
		local bottomCornerPosition = centerPosition + Vector3.new(-ATTACK_RADIUS, -ATTACK_RADIUS, -ATTACK_RADIUS)

		searchRegion = Region3.new(bottomCornerPosition, topCornerPosition)
		searchParts = Workspace:FindPartsInRegion3(searchRegion, maid.instance, math.huge)

		newTarget = nil
		newTargetDistance = nil

		-- Reset to defaults
		searchIndex = 1
	end

	if searchingForTargets then
		-- Search through our list of parts and find attackable humanoids
		local checkedParts = 0
		while searchingForTargets and searchIndex <= #searchParts and checkedParts < MAX_PARTS_PER_HEARTBEAT do
			local currentPart = searchParts[searchIndex]
			if currentPart and isInstaceAttackable(currentPart) then
				local character = currentPart.Parent
				local distance = (character.HumanoidRootPart.Position - maid.humanoidRootPart.Position).magnitude

				-- Determine if the charater is the closest
				if character.Name ~= "FSB" and character.Name ~= "Gopota" and character.Name ~= "Grandma" and character.Name ~= "Homeless" and character.Name ~= "Police Officer" then
					if not newTargetDistance or distance < newTargetDistance then
						newTarget = character.HumanoidRootPart
						newTargetDistance = distance
					end
				end

			end

			searchIndex = searchIndex + 1

			checkedParts = checkedParts + 1
		end

		if searchIndex >= #searchParts then
			target = newTarget
			searchingForTargets = false
			timeSearchEnded = tick()
		end
	end
end

local function attack()
	attacking = true

	local originalWalkSpeed = maid.humanoid.WalkSpeed
	maid.humanoid.WalkSpeed = 35

	maid.attackIdleAnimation:Play()

	local shotsFired = 0
	while attacking and isInstaceAttackable(target) and isAlive() do
		fireGun()

		shotsFired = (shotsFired + 1) % CLIP_CAPACITY

		if shotsFired == CLIP_CAPACITY - 1 then
			maid.reloadAnimation:Play()
			script.Parent.Pistol.Handle.Reload:Play()
			wait(RELOAD_DELAY)
		else
			wait(ATTACK_DELAY)
		end
	end

	maid.humanoid.WalkSpeed = originalWalkSpeed

	maid.attackIdleAnimation:Stop()

	attacking = false
end

--[[
	Event functions
]]

local function onHeartbeat()
	if target then
		-- Point towards the enemy
		maid.alignOrientation.Enabled = true
		maid.worldAttachment.CFrame = CFrame.new(maid.humanoidRootPart.Position, target.Position)
	else
		maid.alignOrientation.Enabled = false
	end

	-- Check if the current target no longer exists or is not attackable
	if not target or not isInstaceAttackable(target) then
		findTargets()
	end
end

local function died()
	target = nil
	attacking = false
	newTarget = nil
	searchParts = nil
	searchingForTargets = false

	maid.heartbeatConnection:Disconnect()

	if RAGDOLL_ENABLED then
		Ragdoll(maid.instance, maid.humanoid)
	end

	if DESTROY_ON_DEATH then
		delay(DEATH_DESTROY_DELAY, function()
			destroy()
		end)
	end
end

--[[
	Connections
]]

maid.heartbeatConnection = RunService.Heartbeat:Connect(function()
	onHeartbeat()
end)

maid.diedConnection = maid.humanoid.Died:Connect(function()
	died()
end)

--[[
	Start
]]

if PATROL_ENABLED then
	coroutine.wrap(function()
		patrol()
	end)()
end

coroutine.wrap(function()
	while isAlive() do
		if target and not attacking and isInstaceAttackable(target) then
			attack()
		end

		wait(1)
	end
end)()
]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[local TrainEnginecar = script.Parent.Parent.Parent.Parent
while wait(1) do
	script.Parent.Text = script.Parent.Parent.Parent.Parent.Top.Value .."L"
	if script.Parent.Parent.Parent.Parent.Top.Value <= 70 then
		script.Parent.Parent.Parent.Parent.Top.Value = 0
		script.Parent.Text = script.Parent.Parent.Parent.Parent.Top.Value .."L"
		script.Parent.Parent.Parent.Parent.Parent["Main Conveyor"].Scripts.Enabled = false
		script.Parent.Parent.Parent.Parent.Ometr["Train Move Sound"]:Stop()
		TrainEnginecar.par.Value.Value = false
		TrainEnginecar.par.Part1.Smoke.Enabled = false
		TrainEnginecar.par.Part2.Smoke.Enabled = false
		TrainEnginecar.par.Part3.Smoke.Enabled = false
		TrainEnginecar.goom.Value.Value = false
		TrainEnginecar.goom.Part1.Smoke.Enabled = false
		TrainEnginecar.goom.Part2.Smoke.Enabled = false
		TrainEnginecar.goom.Part3.Smoke.Enabled = false
		TrainEnginecar.goom.Part4.Smoke.Enabled = false
	end
end]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[local debounse = false
local acriv = true
local op = script.Parent.Parent.Parent.two
local cl = script.Parent.Parent.Parent.one
local pa = script.Parent.Parent.Parent.Solo
script.Parent.Triggered:Connect(function()
	if debounse == false then
		debounse = true
		if acriv then
			acriv = not acriv
			script.Parent.Parent.Open:Play()
			game:GetService("TweenService"):Create(pa, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = op.CFrame}):Play()
			wait(1)
		else
			acriv = not acriv
			game:GetService("TweenService"):Create(pa, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = cl.CFrame}):Play()
			wait(0.5)
			script.Parent.Parent.Close:Play()
		end
		debounse = false
	end
end)

]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Door")
]====]
replacements[ [====[local activ = false
script.Parent.MouseClick:Connect(function()
	if not activ then
		activ = true
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.two.CFrame}):Play()
		wait(0.5)
		script.Parent.Parent.clik:Play()
		script.Parent.Parent.Parent.Parent.gudok.Sound:Play()
		script.Parent.Parent.Parent.Parent.par.Part1.Smoke.Enabled = true
		wait(0.5)
		game:GetService("TweenService"):Create(script.Parent.Parent, TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.one.CFrame}):Play()
		wait(2)
		script.Parent.Parent.Parent.Parent.par.Part1.Smoke.Enabled = false
		activ = false
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Button","Horn")
]====]
replacements[ [====[local one = true
script.Parent.ClickDetector.MouseClick:Connect(function()
	if one == true then
		one = nil
		game:GetService("TweenService"):Create(script.Parent, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.two.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		script.Parent.Parent.Parent.light.blinker.Color = Color3.new(1, 0, 0)
		wait(1)
		one = false
	elseif one == false then
		one = nil
		game:GetService("TweenService"):Create(script.Parent, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.one.CFrame}):Play()
		script.Parent["Lever sound"]:Play()
		script.Parent.Parent.Parent.light.blinker.Color = Color3.new(1, 1, 1)
		wait(1)
		one = true
	end
end)]====] ] = [====[require(game.ServerScriptService.RuRails.Train).BindControl(script,"Toggle")
]====]
replacements[ [====[script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr)
	local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(script.Parent.Name):Clone()
	tool.Parent = workspace
	tool.Handle.Position = script.Parent.Handle.Position
	script.Parent:Destroy()
	plr.Character.ScriptRunZ.kg.Value -= 1
end)
]====] ] = [====[-- Replaced by the shared RuRails systems; retained only to preserve model references.
]====]
replacements[ [====[local larm = script.Parent:FindFirstChild("HumanoidRootPart")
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
]====] ] = [====[local npc=script:FindFirstAncestorOfClass("Model"); require(game.ServerScriptService.RuRails.Enemies).Register(npc)
]====]
replacements[ [====[--------------------- TEMPLATE ASSAULT RIFLE WEAPON ---------------------------
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- MAGIC NUMBERS ABOUT THE TOOL -----
-- How much damage a bullet does
local Damage = 20
-- How many times per second the gun can fire
local FireRate = 1 / 1.33
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 200
-- In radians the minimum accuracy penalty
local MinSpread = 0.05
-- In radian the maximum accuracy penalty
local MaxSpread = 0.1
-- Number of bullets in a clip
local ClipSize = 7
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.shotgun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = 0.0133
-- Time it takes to reload weapon
local ReloadTime = 4
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil

local RecoilAnim
local RecoilTrack = nil

local IconURL = Tool.TextureId  -- URL to the weapon icon asset

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()

-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.PumpSound:Play()
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
			end
			if MyMouse then
				for i = 1,12 do -- Shotgun effect :P
					local targetPoint = MyMouse.Hit.p
					local shootDirection = (targetPoint - Handle.Position).unit
					-- Adjust the shoot direction randomly off by a little bit to account for recoil
					shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread) * shootDirection
					local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
					local bullet
					-- Create a bullet here
					if hitObject then
						bullet = CreateBullet(bulletPos)
					end
					if hitObject and hitObject.Parent then
						local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
						if hitHumanoid then
							local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
							if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							elseif not hitPlayer then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							end
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			Handle.PumpSound:Play()
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		IsShooting = false
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end

function OnKeyDown(key)
	if string.lower(key) == 'r' then
		Reload()
	end
	game.Players.LocalPlayer.PlayerGui.Button.R.Activated:Connect(function()
		Reload()
	end)
end


function OnEquipped(mouse)
	Handle.EquipSound:Play()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end

	if MyMouse then
		-- Disable mouse icon
		MyMouse.Icon = "http://www.roblox.com/asset/?id=18662154"
		MyMouse.Button1Down:connect(OnMouseDown)
		MyMouse.Button1Up:connect(OnMouseUp)
		MyMouse.KeyDown:connect(OnKeyDown)
	end
end


-- Unequip logic here
function OnUnequipped()
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui.Parent = nil
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end]====] ] = [====[local inputCleanup
--------------------- TEMPLATE ASSAULT RIFLE WEAPON ---------------------------
-- Waits for the child of the specified parent
local function WaitForChild(parent, childName)
	while not parent:FindFirstChild(childName) do parent.ChildAdded:wait() end
	return parent[childName]
end

----- MAGIC NUMBERS ABOUT THE TOOL -----
-- How much damage a bullet does
local Damage = 20
-- How many times per second the gun can fire
local FireRate = 1 / 1.33
-- The maximum distance the can can shoot, this value should never go above 1000
local Range = 200
-- In radians the minimum accuracy penalty
local MinSpread = 0.05
-- In radian the maximum accuracy penalty
local MaxSpread = 0.1
-- Number of bullets in a clip
local ClipSize = 7
-- DefaultValue for spare ammo
local SpareAmmo = game.Players.LocalPlayer.Arm.shotgun
-- The amount the aim will increase or decrease by
-- decreases this number reduces the speed that recoil takes effect
local AimInaccuracyStepAmount = 0.0133
-- Time it takes to reload weapon
local ReloadTime = 4
----------------------------------------

-- Colors
local FriendlyReticleColor = Color3.new(0, 1, 0)
local EnemyReticleColor	= Color3.new(1, 0, 0)
local NeutralReticleColor	= Color3.new(1, 1, 1)

local Spread = MinSpread
local AmmoInClip = ClipSize

local Tool = script.Parent
local Handle = WaitForChild(Tool, 'Handle')
local WeaponGui = nil

local LeftButtonDown
local Reloading = false
local IsShooting = false

-- Player specific convenience variables
local MyPlayer = nil
local MyCharacter = nil
local MyHumanoid = nil
local MyTorso = nil
local MyMouse = nil

local RecoilAnim
local RecoilTrack = nil

local IconURL = Tool.TextureId  -- URL to the weapon icon asset

local DebrisService = game:GetService('Debris')
local PlayersService = game:GetService('Players')


local FireSound

local OnFireConnection = nil
local OnReloadConnection = nil

local DecreasedAimLastShot = false
local LastSpreadUpdate = time()

-- this is a dummy object that holds the flash made when the gun is fired
local FlashHolder = nil


local WorldToCellFunction = Workspace.Terrain.WorldToCellPreferSolid
local GetCellFunction = Workspace.Terrain.GetCell

function RayIgnoreCheck(hit, pos)
	if hit then
		if hit.Transparency >= 1 or string.lower(hit.Name) == "water" or
				hit.Name == "Effect" or hit.Name == "Rocket" or hit.Name == "Bullet" or
				hit.Name == "Handle" or hit:IsDescendantOf(MyCharacter) then
			return true
		elseif hit:IsA('Terrain') and pos then
			local cellPos = WorldToCellFunction(Workspace.Terrain, pos)
			if cellPos then
				local cellMat = GetCellFunction(Workspace.Terrain, cellPos.x, cellPos.y, cellPos.z)
				if cellMat and cellMat == Enum.CellMaterial.Water then
					return true
				end
			end
		end
	end
	return false
end

-- @preconditions: vec should be a unit vector, and 0 < rayLength <= 1000
function RayCast(startPos, vec, rayLength)
	local hitObject, hitPos = game.Workspace:FindPartOnRay(Ray.new(startPos + (vec * .01), vec * rayLength), Handle)
	if hitObject and hitPos then
		local distance = rayLength - (hitPos - startPos).magnitude
		if RayIgnoreCheck(hitObject, hitPos) and distance > 0 then
			-- there is a chance here for potential infinite recursion
			return RayCast(hitPos, vec, distance)
		end
	end
	return hitObject, hitPos
end



function TagHumanoid(humanoid, player)
	-- Add more tags here to customize what tags are available.
	while humanoid:FindFirstChild('creator') do
		humanoid:FindFirstChild('creator'):Destroy()
	end 
	local creatorTag = Instance.new("ObjectValue")
	creatorTag.Value = player
	creatorTag.Name = "creator"
	creatorTag.Parent = humanoid
	DebrisService:AddItem(creatorTag, 1.5)

	local weaponIconTag = Instance.new("StringValue")
	weaponIconTag.Value = IconURL
	weaponIconTag.Name = "icon"
	weaponIconTag.Parent = creatorTag
end


local function CreateBullet(bulletPos)
	local bullet = Instance.new('Part', Workspace)
	bullet.FormFactor = Enum.FormFactor.Custom
	bullet.Size = Vector3.new(0.1, 0.1, 0.1)
	bullet.BrickColor = BrickColor.new("Black")
	bullet.Shape = Enum.PartType.Block
	bullet.CanCollide = false
	bullet.CFrame = CFrame.new(bulletPos)
	bullet.Anchored = true
	bullet.TopSurface = Enum.SurfaceType.Smooth
	bullet.BottomSurface = Enum.SurfaceType.Smooth
	bullet.Name = 'Bullet'
	DebrisService:AddItem(bullet, 2.5)
	return bullet
end

local function Reload()
	if not Reloading then
		Reloading = true
		-- Don't reload if you are already full or have no extra ammo
		if AmmoInClip ~= ClipSize and SpareAmmo.Value > 0 then
			if RecoilTrack then
				RecoilTrack:Stop()
			end
			if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
				if WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
					WeaponGui.Crosshair.ReloadingLabel.Visible = true
				end
			end
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.Reload:Play()
			wait(.75)
			script.Parent.Handle.PumpSound:Play()
			-- Only use as much ammo as you have
			local ammoToUse = math.min(ClipSize - AmmoInClip, SpareAmmo.Value)
			AmmoInClip = AmmoInClip + ammoToUse
			SpareAmmo.Value = SpareAmmo.Value - ammoToUse
			UpdateAmmo(AmmoInClip)
			WeaponGui.Reload.Visible = false
		end
		Reloading = false
	end
end

function OnFire()
	if IsShooting then return end
	if MyHumanoid and MyHumanoid.Health > 0 then
		if RecoilTrack and AmmoInClip > 0 then
			RecoilTrack:Play()
		end
		IsShooting = true
		while LeftButtonDown and AmmoInClip > 0 and not Reloading do
			if Spread and not DecreasedAimLastShot then
				Spread = math.min(MaxSpread, Spread + AimInaccuracyStepAmount)
				UpdateCrosshair(Spread)
			end
			DecreasedAimLastShot = not DecreasedAimLastShot
			if Handle:FindFirstChild('FireSound') then
				Handle.FireSound:Play()
				Handle.Flash.Enabled = true
			end
			if MyMouse then
				for i = 1,12 do -- Shotgun effect :P
					local targetPoint = MyMouse.Hit.p
					local shootDirection = (targetPoint - Handle.Position).unit
					-- Adjust the shoot direction randomly off by a little bit to account for recoil
					shootDirection = CFrame.Angles((0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread,
																	(0.5 - math.random()) * 2 * Spread) * shootDirection
					local hitObject, bulletPos = RayCast(Handle.Position, shootDirection, Range)
					local bullet
					-- Create a bullet here
					if hitObject then
						bullet = CreateBullet(bulletPos)
					end
					if hitObject and hitObject.Parent then
						local hitHumanoid = hitObject.Parent:FindFirstChild("Humanoid")
						if hitHumanoid then
							local hitPlayer = game.Players:GetPlayerFromCharacter(hitHumanoid.Parent)
							if MyPlayer.Neutral or (hitPlayer and hitPlayer.TeamColor ~= MyPlayer.TeamColor) then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							elseif not hitPlayer then
								TagHumanoid(hitHumanoid, MyPlayer)
								script.Parent.Damage:FireServer(hitHumanoid, Damage)
								--hitHumanoid:TakeDamage(Damage)
								if bullet then
									bullet:Destroy()
									bullet = nil
									--bullet.Transparency = 1
								end
								Spawn(UpdateTargetHit)
							end
						end
					end
				end
				AmmoInClip = AmmoInClip - 1
				UpdateAmmo(AmmoInClip)
			end
			Handle.PumpSound:Play()
			wait(.2); Handle.Flash.Enabled = false
			wait(FireRate)
			OnMouseUp()
		end
		IsShooting = false
		if AmmoInClip == 0 then
			Handle.Tick:Play()
			WeaponGui.Reload.Visible = true
		end
		if RecoilTrack then
			RecoilTrack:Stop()
		end
	end
end

local TargetHits = 0
function UpdateTargetHit()
	TargetHits = TargetHits + 1
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = true
	end
	wait(0.5)
	TargetHits = TargetHits - 1
	if TargetHits == 0 and WeaponGui and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('TargetHitImage') then
		WeaponGui.Crosshair.TargetHitImage.Visible = false
	end
end

function UpdateCrosshair(value, mouse)
	if WeaponGui then
		local absoluteY = 650
		WeaponGui.Crosshair:TweenSize(
			UDim2.new(0, value * absoluteY * 2 + 23, 0, value * absoluteY * 2 + 23),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Linear,
			0.33)
	end
end

function UpdateAmmo(value)
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('ClipAmmo') then
		WeaponGui.AmmoHud.ClipAmmo.Text = AmmoInClip
		if value > 0 and WeaponGui:FindFirstChild('Crosshair') and WeaponGui.Crosshair:FindFirstChild('ReloadingLabel') then
			WeaponGui.Crosshair.ReloadingLabel.Visible = false
		end
	end
	if WeaponGui and WeaponGui:FindFirstChild('AmmoHud') and WeaponGui.AmmoHud:FindFirstChild('TotalAmmo') then
		WeaponGui.AmmoHud.TotalAmmo.Text = SpareAmmo.Value
	end
end


function OnMouseDown()
	LeftButtonDown = true
	OnFire()
end

function OnMouseUp()
	LeftButtonDown = false
end




function OnEquipped(mouse)
	Handle.EquipSound:Play()
	RecoilAnim = WaitForChild(Tool, 'Recoil')
	FireSound  = WaitForChild(Handle, 'FireSound')

	MyCharacter = Tool.Parent
	MyPlayer = game:GetService('Players'):GetPlayerFromCharacter(MyCharacter)
	MyHumanoid = MyCharacter:FindFirstChild('Humanoid')
	MyTorso = MyCharacter:FindFirstChild('Torso')
	MyMouse = mouse
	WeaponGui = WaitForChild(Tool, 'WeaponHud'):Clone()
	if WeaponGui and MyPlayer then
		WeaponGui.Parent = MyPlayer.PlayerGui
		UpdateAmmo(AmmoInClip)
	end
	if RecoilAnim then
		RecoilTrack = MyHumanoid:LoadAnimation(RecoilAnim)
	end

if inputCleanup then inputCleanup() end
inputCleanup = require(game.ReplicatedStorage.RuRails.WeaponInput).Bind(Tool,MyMouse,OnMouseDown,OnMouseUp,Reload)
end


-- Unequip logic here
function OnUnequipped()
	if inputCleanup then inputCleanup(); inputCleanup=nil end
	LeftButtonDown = false
	Reloading = false
	MyCharacter = nil
	MyHumanoid = nil
	MyTorso = nil
	MyPlayer = nil
	MyMouse = nil
	if OnFireConnection then
		OnFireConnection:disconnect()
	end
	if OnReloadConnection then
		OnReloadConnection:disconnect()
	end
	if FlashHolder then
		FlashHolder = nil
	end
	if WeaponGui then
		WeaponGui:Destroy()
		WeaponGui = nil
	end
	if RecoilTrack then
		RecoilTrack:Stop()
	end
end

local function SetReticleColor(color)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') then
		for _, line in pairs(WeaponGui.Crosshair:GetChildren()) do
			if line:IsA('Frame') then
				line.BorderColor3 = color
			end
		end
	end
end


Tool.Equipped:connect(OnEquipped)
Tool.Unequipped:connect(OnUnequipped)

while true do
	wait(0.033)
	if WeaponGui and WeaponGui:FindFirstChild('Crosshair') and MyMouse then
		WeaponGui.Crosshair.Position = UDim2.new(0, MyMouse.X, 0, MyMouse.Y)
		SetReticleColor(NeutralReticleColor)

		local target = MyMouse.Target
		if target and target.Parent then
			local player = PlayersService:GetPlayerFromCharacter(target.Parent)
			if player then
				if MyPlayer.Neutral or player.TeamColor ~= MyPlayer.TeamColor then
					SetReticleColor(EnemyReticleColor)
				else
					SetReticleColor(FriendlyReticleColor)
				end
			end
		end
	end
	if Spread and not IsShooting then
		local currTime = time()
		if currTime - LastSpreadUpdate > FireRate * 2 then
			LastSpreadUpdate = currTime
			Spread = math.max(MinSpread, Spread - AimInaccuracyStepAmount)
			UpdateCrosshair(Spread, MyMouse)
		end
	end
end]====]
return { Apply = function() local n=0 for _,s in game:GetDescendants() do if s:IsA("LuaSourceContainer") then local replacement=replacements[s.Source] if replacement then s.Source=replacement n+=1 end end end print("RuRails migrated scripts:",n) return n end }
