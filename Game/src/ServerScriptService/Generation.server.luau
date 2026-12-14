local Terain = game.ReplicatedStorage.Models.Models.Terain
local PosXTer = 0
local PrePosXTer = 0
local StrucName = {"Trash", "SmallHouse", "Road", "House", "Bank", "5-House", "GasStation", "Town", "Barier", "Apartment", "House2", "House3", "House4", "Electrical Lines", "UtilityPole2", "Complecks"}
local StaticStrucName = {"Road", "GasStation", "Town", "Barier", "Electrical Lines", "UtilityPole2"}
local UnStaticStrucName = {"Trash", "SmallHouse", "House", "Bank", "5-House", "Apartment", "House2", "House3", "House4", "Complecks"}
local DecorName = {"SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SnowTree", "SmowMan"}
local ToolName = {"HatRUS", "AK47", "C4", "Gun", "Healing  Drink", "Metal", "Mini Gun", "RocketLauncher", "Shot gun", "Speed Drink", "SprialWiring", "Сanister", "AmmunitionAK47", "AmmunitionGun", "AmmunitionMiniGun", "AmmunitionRocketLauncher", "AmmunitionShotGun", "Bag", "HatSSSR", "KInife", "Battery", "FlashLight", "WoodenChair"}
local PersonName = {"FSB", "Gopota", "Grandma", "Homeless", "Police Officer"}







function MoveCF(Part,Pos,Bool)
	Bool = Bool or false
	if Bool == true then
		Part:FindFirstChild("HumanoidRootPart").CFrame = Part:FindFirstChild("HumanoidRootPart").CFrame + Pos
	else
		for _, child in ipairs(Part:GetDescendants()) do
			if child.ClassName == "BasePart" or child.ClassName == "Part" or child.ClassName == "UnionOperation"  or child.ClassName == "MeshPart" or child.ClassName == "WedgePart" or child.ClassName == "CornerWedgePart" or child.ClassName == "SpherePart" or child.ClassName == "CylinderPart" then
				child.CFrame = child.CFrame + Pos
			end
		end
	end
end








function StrSpawn(Ter)
	for i = 0, math.random(1,2), 1 do
		local static = false
		local Struc = game.ReplicatedStorage.Models.Models.Structurs[StrucName[math.random(1,16)]]:Clone()
		for i,v in ipairs(StaticStrucName) do
			if Struc.Name == v then
				static = true
			end
		end
		SpawnDecor(Ter)
		_Spawn(Struc,Ter,static)
		if Struc.Name ~= "RadioTower" and Struc.Name ~= "SmowMan" and Struc.Name ~= "Electrical Lines" and Struc.Name ~= "UtilityPole2" then
			ChancesTool(Struc)
		end
		if Ter.Name == "End" then
			ChancesTool(Ter.Spawn)
		end
		Struc.Parent = Ter.Structurs
	end
end





-- ======= настройки сетки и проверки =======
local cellSize = 20               -- шаг сетки для резервирования (подбери под размеры построек)
local occupiedCells = {}          -- занятие ячеек (ключ: "ix_iz")
local safetyMargin = 1.2          -- множитель для GetExtentsSize (запас)

-- сброс ячеек (вызывать при загрузке новой порции террейна)
local function ClearOccupiedCells()
	occupiedCells = {}
end

local function cellKeyFromPos(x,z)
	return tostring(math.floor(x / cellSize)) .. "_" .. tostring(math.floor(z / cellSize))
end

local function reserveCellsForBox(centerCFrame, size)
	local halfX = size.X / 2
	local halfZ = size.Z / 2
	-- шаг по ячейкам в пределах бокса
	for xx = centerCFrame.Position.X - halfX, centerCFrame.Position.X + halfX, cellSize do
		for zz = centerCFrame.Position.Z - halfZ, centerCFrame.Position.Z + halfZ, cellSize do
			occupiedCells[cellKeyFromPos(xx, zz)] = true
		end
	end
end

local function isBoxCellsFree(centerCFrame, size)
	local halfX = size.X / 2
	local halfZ = size.Z / 2
	for xx = centerCFrame.Position.X - halfX, centerCFrame.Position.X + halfX, cellSize do
		for zz = centerCFrame.Position.Z - halfZ, centerCFrame.Position.Z + halfZ, cellSize do
			if occupiedCells[cellKeyFromPos(xx, zz)] then
				return false
			end
		end
	end
	return true
end

-- получить высоту земли/поверхности под координатами (используем raycast сверху вниз)
local function getGroundY(x,z)
	local rayOrigin = Vector3.new(x, 500, z)
	local rayDirection = Vector3.new(0, -1000, 0)
	local rp = RaycastParams.new()
	-- не игнорируем ничего — хотим попасть по Terrain и по частям карты
	rp.FilterType = Enum.RaycastFilterType.Blacklist
	rp.FilterDescendantsInstances = {} -- можно добавить конкретные объекты, которые надо игнорировать
	local res = workspace:Raycast(rayOrigin, rayDirection, rp)
	if res and res.Position then
		return res.Position.Y
	end
	return 0
end

-- улучшённая CanPlace: использует GetExtentsSize и учитывает ориентацию (через передаваемый CFrame)
local function CanPlace(model, placeCFrame)
	-- если модель пуста — считать свободным
	local size = model:GetExtentsSize()
	if size == Vector3.new(0,0,0) then
		return true
	end

	-- добавляем запас
	local checkSize = size * safetyMargin

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Blacklist
	-- исключаем саму модель (она ещё не в workspace) и Terrain чтобы земля не считалась коллизией
	params.FilterDescendantsInstances = {model, workspace.Terrain}

	local parts = workspace:GetPartBoundsInBox(placeCFrame, checkSize, params)
	return (#parts == 0)
end
-- ======= конец блока настроек =======






function _Spawn(Struc,Ter,static)
	local ranX, ranZ, OPov = 0, 0, 0
	local world = Ter.Spawn
	local cframe
	OPov = math.random(-180, 180)
	
	
	
	
	local tries = 0
	repeat
		if math.random(1,2) == 1 then
			if world.Part1.Position.X > world.Part2.Position.X then
				ranX = math.random(world.Part2.Position.X, world.Part1.Position.X)
			else
				ranX = math.random(world.Part1.Position.X, world.Part2.Position.X)
			end

			if world.Part1.Position.Z > world.Part2.Position.Z then
				ranZ = math.random(world.Part2.Position.Z, world.Part1.Position.Z)
			else
				ranZ = math.random(world.Part1.Position.Z, world.Part2.Position.Z)
			end
		else
			if world.Part3.Position.X > world.Part4.Position.X then
				ranX = math.random(world.Part4.Position.X, world.Part3.Position.X)
			else
				ranX = math.random(world.Part3.Position.X, world.Part4.Position.X)
			end

			if world.Part3.Position.Z > world.Part4.Position.Z then
				ranZ = math.random(world.Part4.Position.Z, world.Part3.Position.Z)
			else
				ranZ = math.random(world.Part3.Position.Z, world.Part4.Position.Z)
			end
		end
		if static then
			ranZ = 0
			OPov = 0
		end
		cframe = CFrame.new(ranX,0,ranZ) * CFrame.Angles(math.rad(0),math.rad(OPov),math.rad(0))
		tries += 1
	until (cframe and CanPlace(Struc, cframe)) or tries > 10
	

	
	if cframe then
		local part = game.ReplicatedStorage.Parts.Part:Clone()
		part.CFrame = cframe
		part.Parent = workspace

		Struc:PivotTo(Struc:GetPivot() * CFrame.Angles(0, math.rad(part.Orientation.Y), 0))
		MoveCF(Struc,part.Position)
		part:Destroy()
	else
		print("Не удалось найти место для:", Struc.Name)
	end
	
	
	
	

	
	

	local IfReals = false
	local IfRoad = false
	local Ters = 0
	if Ter:FindFirstChild("RealsTrue") then
		Ters += 1
		IfReals = true
	end
	if Ter:FindFirstChild("RoadTrue") then
		Ters += 1
		IfRoad = true
	end
	local RealsBuild = false
	local RoadBuild = false
	for i = 0,Ters,1 do
		local world
		if Ter:FindFirstChild("RealsTrue") and IfReals and RealsBuild == false then
			RealsBuild = true
			world = Ter.Spawn.Reals
		elseif Ter:FindFirstChild("RoadTrue") and IfRoad and RoadBuild == false then
			RoadBuild = true
			world = Ter.Spawn.Road
		else
			return
		end
		local static = false
		local Struc = game.ReplicatedStorage.Models.Models.Structurs[UnStaticStrucName[math.random(1,10)]]:Clone()
		for i,v in ipairs(StaticStrucName) do
			if Struc.Name == v then
				static = true
			end
		end
		local ranX, ranZ, OPov = 0, 0, 0
		
		
		
		local tries = 0
		repeat
			if math.random(1,2) == 1 then
				if world.Part1.Position.X > world.Part2.Position.X then
					ranX = math.random(world.Part2.Position.X, world.Part1.Position.X)
				else
					ranX = math.random(world.Part1.Position.X, world.Part2.Position.X)
				end

				if world.Part1.Position.Z > world.Part2.Position.Z then
					ranZ = math.random(world.Part2.Position.Z, world.Part1.Position.Z)
				else
					ranZ = math.random(world.Part1.Position.Z, world.Part2.Position.Z)
				end
			else
				if world.Part3.Position.X > world.Part4.Position.X then
					ranX = math.random(world.Part4.Position.X, world.Part3.Position.X)
				else
					ranX = math.random(world.Part3.Position.X, world.Part4.Position.X)
				end

				if world.Part3.Position.Z > world.Part4.Position.Z then
					ranZ = math.random(world.Part4.Position.Z, world.Part3.Position.Z)
				else
					ranZ = math.random(world.Part3.Position.Z, world.Part4.Position.Z)
				end
			end
			if static then
				ranZ = 0
				OPov = 0
			end
			cframe = CFrame.new(ranX,0,ranZ) * CFrame.Angles(math.rad(0),math.rad(OPov),math.rad(0))
			tries += 1
		until (cframe and CanPlace(Struc, cframe)) or tries > 10



		if cframe then
			local part = game.ReplicatedStorage.Parts.Part:Clone()
			part.CFrame = cframe
			part.Parent = workspace

			Struc:PivotTo(Struc:GetPivot() * CFrame.Angles(0, math.rad(part.Orientation.Y), 0))
			MoveCF(Struc,part.Position)
			part:Destroy()
		else
			print("Не удалось найти место для:", Struc.Name)
		end
		
		
		
		if Struc.Name ~= "RadioTower" and Struc.Name ~= "SmowMan"then
			ChancesTool(Struc)
		end
		Struc.Parent = Ter.Structurs
	end
end






function SpawnDecor(Ter)
	for i = 0, math.random(50,100), 1 do
		local Decor = game.ReplicatedStorage.Models.Models.Decor[DecorName[math.random(1,15)]]:Clone()
		local ranX, ranZ, OPov = 0, 0, 0
		local world = Ter.SpawnDecor
		local cframe
		OPov = math.random(-180, 180)



		local tries = 0
		repeat
			if math.random(1,2) == 1 then
				if world.Part1.Position.X > world.Part2.Position.X then
					ranX = math.random(world.Part2.Position.X, world.Part1.Position.X)
				else
					ranX = math.random(world.Part1.Position.X, world.Part2.Position.X)
				end

				if world.Part1.Position.Z > world.Part2.Position.Z then
					ranZ = math.random(world.Part2.Position.Z, world.Part1.Position.Z)
				else
					ranZ = math.random(world.Part1.Position.Z, world.Part2.Position.Z)
				end
			else
				if world.Part3.Position.X > world.Part4.Position.X then
					ranX = math.random(world.Part4.Position.X, world.Part3.Position.X)
				else
					ranX = math.random(world.Part3.Position.X, world.Part4.Position.X)
				end

				if world.Part3.Position.Z > world.Part4.Position.Z then
					ranZ = math.random(world.Part4.Position.Z, world.Part3.Position.Z)
				else
					ranZ = math.random(world.Part3.Position.Z, world.Part4.Position.Z)
				end
			end
			cframe = CFrame.new(ranX,0,ranZ) * CFrame.Angles(math.rad(0),math.rad(OPov),math.rad(0))
			tries += 1
		until (cframe and CanPlace(Decor, cframe)) or tries > 10



		if cframe then
			local part = game.ReplicatedStorage.Parts.Part:Clone()
			part.CFrame = cframe
			part.Parent = workspace

			Decor:PivotTo(Decor:GetPivot() * CFrame.Angles(0, math.rad(part.Orientation.Y), 0))
			MoveCF(Decor,part.Position)
			part:Destroy()
			Decor.Parent = Ter.Decors
		else
			print("Не удалось найти место для:", Decor.Name)
		end
	end
	
	local IfReals = false
	local IfRoad = false
	local Ters = 0
	if Ter:FindFirstChild("RealsTrue") then
		Ters += 1
		IfReals = true
	end
	if Ter:FindFirstChild("RoadTrue") then
		Ters += 1
		IfRoad = true
	end
	local RealsBuild = false
	local RoadBuild = false
	for i = 0,Ters,1 do
		local world = Ter.SpawnDecor
		if Ter:FindFirstChild("RealsTrue") and IfReals and RealsBuild == false then
			RealsBuild = true
			world = Ter.SpawnDecor.Reals
		elseif Ter:FindFirstChild("RoadTrue") and IfRoad and RoadBuild == false then
			RoadBuild = true
			world = Ter.SpawnDecor.Road
		else
			return
		end
		for j = 0, math.random(50,100), 1 do
			local Decor = game.ReplicatedStorage.Models.Models.Decor[DecorName[math.random(1,15)]]:Clone()
			local ranX, ranZ, OPov = 0, 0, 0
			local cframe
			OPov = math.random(-180, 180)



			local tries = 0
			repeat
				if math.random(1,2) == 1 then
					if world.Part1.Position.X > world.Part2.Position.X then
						ranX = math.random(world.Part2.Position.X, world.Part1.Position.X)
					else
						ranX = math.random(world.Part1.Position.X, world.Part2.Position.X)
					end

					if world.Part1.Position.Z > world.Part2.Position.Z then
						ranZ = math.random(world.Part2.Position.Z, world.Part1.Position.Z)
					else
						ranZ = math.random(world.Part1.Position.Z, world.Part2.Position.Z)
					end
				else
					if world.Part3.Position.X > world.Part4.Position.X then
						ranX = math.random(world.Part4.Position.X, world.Part3.Position.X)
					else
						ranX = math.random(world.Part3.Position.X, world.Part4.Position.X)
					end

					if world.Part3.Position.Z > world.Part4.Position.Z then
						ranZ = math.random(world.Part4.Position.Z, world.Part3.Position.Z)
					else
						ranZ = math.random(world.Part3.Position.Z, world.Part4.Position.Z)
					end
				end
				cframe = CFrame.new(ranX,0,ranZ) * CFrame.Angles(math.rad(0),math.rad(OPov),math.rad(0))
				tries += 1
			until (cframe and CanPlace(Decor, cframe)) or tries > 10



			if cframe then
				local part = game.ReplicatedStorage.Parts.Part:Clone()
				part.CFrame = cframe
				part.Parent = workspace

				Decor:PivotTo(Decor:GetPivot() * CFrame.Angles(0, math.rad(part.Orientation.Y), 0))
				MoveCF(Decor,part.Position)
				part:Destroy()
				Decor.Parent = Ter.Decors
			else
				print("Не удалось найти место для:", Decor.Name)
			end
		end
	end
end






function ChancesTool(Struc)
	for i = 0,math.random(2,10),1 do
		local Tool
		local ran = math.random(1,2800)
		if ran <= 50 then
			Tool = game.ReplicatedStorage.Models.Tools["AK47"]:Clone()
		elseif ran <= 100 then
			Tool = game.ReplicatedStorage.Models.Tools["AmmunitionAK47"]:Clone()
		elseif ran <= 150 then
			Tool = game.ReplicatedStorage.Models.Tools["AmmunitionGun"]:Clone()
		elseif ran <= 200 then
			Tool = game.ReplicatedStorage.Models.Tools["AmmunitionMiniGun"]:Clone()
		elseif ran <= 250 then
			Tool = game.ReplicatedStorage.Models.Tools["AmmunitionRocketLauncher"]:Clone()
		elseif ran <= 300 then
			Tool = game.ReplicatedStorage.Models.Tools["AmmunitionShotGun"]:Clone()
		elseif ran <= 400 then
			Tool = game.ReplicatedStorage.Models.Tools["Bag"]:Clone()
		elseif ran <= 450 then
			Tool = game.ReplicatedStorage.Models.Tools["Broken bottle"]:Clone()
		elseif ran <= 500 then
			Tool = game.ReplicatedStorage.Models.Tools["C4"]:Clone()
		elseif ran <= 550 then
			Tool = game.ReplicatedStorage.Models.Tools["Gun"]:Clone()
		elseif ran <= 600 then
			Tool = game.ReplicatedStorage.Models.Tools["HatRUS"]:Clone()
		elseif ran <= 750 then
			Tool = game.ReplicatedStorage.Models.Tools["Healing  Drink"]:Clone()
		elseif ran <= 850 then
			Tool = game.ReplicatedStorage.Models.Tools["Metal"]:Clone()
		elseif ran <= 900 then
			Tool = game.ReplicatedStorage.Models.Tools["Mini Gun"]:Clone()
		elseif ran <= 950 then
			Tool = game.ReplicatedStorage.Models.Tools["RocketLauncher"]:Clone()
		elseif ran <= 1000 then
			Tool = game.ReplicatedStorage.Models.Tools["Shot gun"]:Clone()
		elseif ran <= 1100 then
			Tool = game.ReplicatedStorage.Models.Tools["Speed Drink"]:Clone()
		elseif ran <= 1200 then
			Tool = game.ReplicatedStorage.Models.Tools["SprialWiring"]:Clone()
		elseif ran <= 1300 then
			Tool = game.ReplicatedStorage.Models.Tools["Сanister"]:Clone()
		elseif ran <= 1400 then
			Tool = game.ReplicatedStorage.Models.Mebel["Cassette"]:Clone()
		elseif ran <= 1500 then
			Tool = game.ReplicatedStorage.Models.Mebel["Chair"]:Clone()
		elseif ran <= 1600 then
			Tool = game.ReplicatedStorage.Models.Mebel["Fridge"]:Clone()
		elseif ran <= 1700 then
			Tool = game.ReplicatedStorage.Models.Mebel["Gramophone"]:Clone()
		elseif ran <= 1800 then
			Tool = game.ReplicatedStorage.Models.Mebel["Microwave"]:Clone()
		elseif ran <= 1900 then
			Tool = game.ReplicatedStorage.Models.Mebel["Old Table"]:Clone()
		elseif ran <= 2000 then
			Tool = game.ReplicatedStorage.Models.Mebel["RadioMag"]:Clone()
		elseif ran <= 2100 then
			Tool = game.ReplicatedStorage.Models.Mebel["RadioStal"]:Clone()
		elseif ran <= 2200 then
			Tool = game.ReplicatedStorage.Models.Mebel["RadioVintage"]:Clone()
		elseif ran <= 2300 then
			Tool = game.ReplicatedStorage.Models.Mebel["Small Table"]:Clone()
		elseif ran <= 2400 then
			Tool = game.ReplicatedStorage.Models.Mebel["TV"]:Clone()
		elseif ran <= 2450 then
			Tool = game.ReplicatedStorage.Models.Tools["HatSSSR"]:Clone()
		elseif ran <= 2500 then
			Tool = game.ReplicatedStorage.Models.Tools["KInife"]:Clone()
		elseif ran <= 2600 then
			Tool = game.ReplicatedStorage.Models.Tools["Battery"]:Clone()
		elseif ran <= 2700 then
			Tool = game.ReplicatedStorage.Models.Tools["FlashLight"]:Clone()
		elseif ran <= 2800 then
			Tool = game.ReplicatedStorage.Models.Tools["WoodenChair"]:Clone()
		end
		CalculateToolPer(Tool,Struc, false)
		Tool.Parent = Struc.Tools
	end
	for i = 0,math.random(1,5),1 do
		local Pers
		local ran = math.random(1,100)
		if ran <= 10 then
			Pers = game.ReplicatedStorage.Models.Persons["FSB"]:Clone()
		elseif ran <= 30 then
			Pers = game.ReplicatedStorage.Models.Persons["PoliceOfficer"]:Clone()
		elseif ran <= 50 then
			Pers = game.ReplicatedStorage.Models.Persons["Gopota"]:Clone()
		elseif ran <= 70 then
			Pers = game.ReplicatedStorage.Models.Persons["Homeless"]:Clone()
		elseif ran <= 100 then
			Pers = game.ReplicatedStorage.Models.Persons["Grandma"]:Clone()
		end
		CalculateToolPer(Pers,Struc, true)
		Pers.Parent = Struc.Persons
	end
end









function CalculateToolPer(Part,Struc,Bool)
	local ranX, ranZ, ranY = 0, 0, 0
	local cframe


	local tries = 0
	repeat
		if Struc.Spawn.Part1.Position.X > Struc.Spawn.Part2.Position.X then
			ranX = math.random(Struc.Spawn.Part2.Position.X, Struc.Spawn.Part1.Position.X)
		else
			ranX = math.random(Struc.Spawn.Part1.Position.X, Struc.Spawn.Part2.Position.X)
		end

		if Struc.Spawn.Part1.Position.Z > Struc.Spawn.Part2.Position.Z then
			ranZ = math.random(Struc.Spawn.Part2.Position.Z, Struc.Spawn.Part1.Position.Z)
		else
			ranZ = math.random(Struc.Spawn.Part1.Position.Z, Struc.Spawn.Part2.Position.Z)
		end
		if Struc.Name == "5-House" then
			if Struc.Spawn.Part1.Position.Y > Struc.Spawn.Part2.Position.Y then
				ranY = math.random(Struc.Spawn.Part2.Position.Y, Struc.Spawn.Part1.Position.Y)
			else
				ranY = math.random(Struc.Spawn.Part1.Position.Y, Struc.Spawn.Part2.Position.Y)
			end
		end
		
		cframe = CFrame.new(ranX,ranY,ranZ)
		tries += 1
	until (cframe and CanPlace(Part, cframe)) or tries > 10


	if cframe then
		local prt = game.ReplicatedStorage.Parts.Part:Clone()
		prt.CFrame = cframe
		prt.Parent = workspace

		MoveCF(Part,prt.Position, Bool)
		prt:Destroy()
	else
		print("Не удалось найти место для:", Part.Name)
	end
end








local Start = Terain["Start"]:Clone()
MoveCF(Start, Vector3.new(PrePosXTer,0,0))
StrSpawn(Start)
Start.Parent = workspace.Models.Terain
Trai = Terain["Train"]:Clone()
Trai.Parent = workspace.Models.Terain
PosXTer -= 2045
for i = 0,3,1 do
	local ran = math.random(1,150)
	if ran <= 10 then
		local norm = Terain["Povorite"]:Clone()
		MoveCF(norm, Vector3.new(PosXTer,0,0))
		StrSpawn(norm)
		PosXTer -= 2045
		norm.Parent = workspace.Models.Terain
	elseif ran <= 20 then
		local norm = Terain["Reals"]:Clone()	
		MoveCF(norm, Vector3.new(PosXTer,0,0))
		StrSpawn(norm)
		PosXTer -= 2045
		norm.Parent = workspace.Models.Terain
	elseif ran <= 30 then
		local norm = Terain["Road"]:Clone()	
		MoveCF(norm, Vector3.new(PosXTer,0,0))
		StrSpawn(norm)
		PosXTer -= 2045
		norm.Parent = workspace.Models.Terain
	elseif ran <= 40 then
		local norm = Terain["Road2"]:Clone()	
		MoveCF(norm, Vector3.new(PosXTer,0,0))
		StrSpawn(norm)
		PosXTer -= 2045
		norm.Parent = workspace.Models.Terain
	elseif ran <= 50 then
		local norm = Terain["Reals2"]:Clone()	
		MoveCF(norm, Vector3.new(PosXTer,0,0))
		StrSpawn(norm)
		PosXTer -= 2045
		norm.Parent = workspace.Models.Terain
	else
		local norm = Terain["Clasic"]:Clone()
		MoveCF(norm, Vector3.new(PosXTer,0,0))
		StrSpawn(norm)
		PosXTer -= 2045
		norm.Parent = workspace.Models.Terain
	end
	task.wait(0.1)
end
local LoadToch = game.ReplicatedStorage.Parts["LoadToch"]:Clone()
local LoadBol = true
LoadToch.CFrame = LoadToch.CFrame + Vector3.new(PosXTer+5000,0,0)
LoadToch.Parent = workspace.Models.Terain



function Load()
	local LoadBol2 = false
	if PosXTer < -100000 then
		local End = Terain["End"]:Clone()
		MoveCF(End, Vector3.new(PosXTer,0,0))
		StrSpawn(End)
		End.Parent = workspace.Models.Terain
		return
	end
	for i = 0,3,1 do
		local ran = math.random(1,150)
		if ran <= 10 then
			local norm = Terain["Povorite"]:Clone()
			MoveCF(norm, Vector3.new(PosXTer,0,0))
			StrSpawn(norm)
			PosXTer -= 2045
			norm.Parent = workspace.Models.Terain
		elseif ran <= 20 then
			local norm = Terain["Reals"]:Clone()
			MoveCF(norm, Vector3.new(PosXTer,0,0))
			StrSpawn(norm)
			PosXTer -= 2045
			norm.Parent = workspace.Models.Terain
		elseif ran <= 30 then
			local norm = Terain["Road"]:Clone()
			MoveCF(norm, Vector3.new(PosXTer,0,0))
			StrSpawn(norm)
			PosXTer -= 2045
			norm.Parent = workspace.Models.Terain
		elseif ran <= 40 then
			local norm = Terain["Road2"]:Clone()	
			MoveCF(norm, Vector3.new(PosXTer,0,0))
			StrSpawn(norm)
			PosXTer -= 2045
			norm.Parent = workspace.Models.Terain
		elseif ran <= 50 then
			local norm = Terain["Reals2"]:Clone()	
			MoveCF(norm, Vector3.new(PosXTer,0,0))
			StrSpawn(norm)
			PosXTer -= 2045
			norm.Parent = workspace.Models.Terain
		else
			local norm = Terain["Clasic"]:Clone()
			MoveCF(norm, Vector3.new(PosXTer,0,0))
			StrSpawn(norm)
			PosXTer -= 2045
			norm.Parent = workspace.Models.Terain
		end
		task.wait(1)
	end 
	for _, child in ipairs(workspace.Models.Terain:GetChildren()) do 
		if child.Name ~= "Train" and child.Name ~= "LoadToch" then
			if child.Basa.Basa.Position.X > PrePosXTer then
				task.delay(1, function() child:Destroy() end)
			end
		end
	end
	local NewStart = game.ReplicatedStorage.Models.Models.Terain.Start:Clone()
	MoveCF(NewStart, Vector3.new(PrePosXTer,0,0))
	NewStart.Parent = workspace.Models.Terain
	local LoadToc = game.ReplicatedStorage.Parts["LoadToch"]:Clone()
	LoadToc.CFrame = LoadToc.CFrame + Vector3.new(PosXTer+4090,0,0)
	LoadToc.Parent = workspace.Models.Terain
	PrePosXTer = PosXTer + 8180
	task.wait(0.1)
	LoadBol2 = true
	LoadToc.Touched:Connect(function(hit)
		if LoadBol2 == true and game.Players:FindFirstChild(hit.Parent.Name) ~= nil then
			task.delay(1, function() LoadToc:Destroy() end)
			LoadBol2 = false
			Load()
		end
	end)
end



LoadToch.Touched:Connect(function(hit)
	if LoadBol == true and game.Players:FindFirstChild(hit.Parent.Name) ~= nil then
		task.delay(1, function() LoadBol:Destroy() end)
		LoadBol = false
		Load()
	end
end)

