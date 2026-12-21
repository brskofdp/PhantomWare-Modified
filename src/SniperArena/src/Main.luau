local Shared = getgenv and getgenv() or _G
local Modules = Shared.ns__PhantomWare__Modules
local EntityService = Modules.EntityService
local CameraController = Modules.Camera
local CombatService = Modules.Combat
local GameService = Modules.Game
local CombatComponents = Modules.Components
local GameConfig = Modules.Config
local Constant = Modules.Constant
local Settings = Modules.Settings
local VisualComponents = Modules.VisualComponents
local ReplicateService = Modules.Replicate
local Protected = setmetatable({clonerefFunction = cloneref or clone_ref or clonereference or clone_reference}, {__index = function(self, Object)
    local Success, Result = pcall(self.clonerefFunction, Object)
    return if Success and Result then Result else Object
end})

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = Protected[game:GetService("CoreGui")]
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/nikoladhima/PhantomWare/refs/heads/main/src/SniperArena/src/libs/UI.luau"))()
local ImDrawing = loadstring(game:HttpGet("https://raw.githubusercontent.com/nikoladhima/PhantomWare/refs/heads/main/src/SniperArena/src/libs/ImDrawing.luau"))()

local function ns__hooktablefunction(Table, Index, Replacement)
	local Original = Table[Index]
	Table[Index] = function(...)
		return Replacement(Original, ...)
	end
	return Original
end

local function Connect(Signal, Callback, Holder)
	local Connection = Signal:Connect(Callback)
	table.insert(Holder, Connection)
	return Connection
end

local LocalCharacter, LocalHumanoid, LocalRoot
local function CacheLocalCharacter(Character)
	LocalCharacter, LocalHumanoid, LocalRoot = Character, nil, nil
	if Character then
		local Humanoid = Character:WaitForChild("Humanoid")
		local Root = Character:WaitForChild("HumanoidRootPart")
		if Character == LocalCharacter then
			LocalHumanoid, LocalRoot = Humanoid, Root
		end
	end
end

LocalPlayer.CharacterAdded:Connect(CacheLocalCharacter)
LocalPlayer.CharacterRemoving:Connect(CacheLocalCharacter)
task.spawn(CacheLocalCharacter, LocalPlayer.Character and LocalPlayer.Character.Parent and LocalPlayer.Character)

local ViewportSizeX = Camera.ViewportSize.X
local ViewportSizeY = Camera.ViewportSize.Y
local ScreenCenter = Camera.ViewportSize * 0.5
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	ViewportSizeX = Camera.ViewportSize.X
	ViewportSizeY = Camera.ViewportSize.Y
	ScreenCenter = Camera.ViewportSize * 0.5
end)

local Aiming = {
	Aimbot_Enabled = false,
	Aimbot_Type = "Camera",
	Aimbot_Part = "Head",
	Aimbot_Smoothness = 1,
	Aimbot_HitChance = 100,
	Aimbot_HitScanning = false,
	Aimbot_HitScanningMode = "Cardinal",
	Aimbot_HitScanningRadius = 1,
	Aimbot_TriggerBot = false,
	Aimbot_TriggerBotParts = {Head = true, Torso = true, Arms = true, Legs = true},
	Aimbot_TriggerBotReactionDelay = 0,
	Aimbot_TriggerBotShotDelay = 0,
	Aimbot_ForceFieldCheck = true,
	Aimbot_WallCheck = true,
	Aimbot_WallCheckAction = "Ignore Target",

	Aimbot_FOVCircle = false,
	Aimbot_FOVCircleColor = Color3.new(1, 1, 1),
	Aimbot_FOVCircleOpacity = 1,
	Aimbot_FOVCircleRadius = 150,
	Aimbot_FOVCircleThickness = 1,
	Aimbot_FOVCircleFilled = false,
	Aimbot_FOVCircleDotted = false,
	Aimbot_FOVCircleFireExpansion = false,
	Aimbot_FOVCircleFireAmount = 30,
	Aimbot_FOVCircleFireDuration = 0.2,
	Aimbot_FOVCircleFollowTarget = false,

	Aimbot_TargetTracer = false,
	Aimbot_TargetTracerColor = Color3.new(1, 1, 1),
	Aimbot_TargetTracerOpacity = 1,

	RageBot_Enabled = false,
	RageBot_Part = "Head",

	RageBot_HitScanning = false,
	RageBot_HitScanningMode = "Cardinal",
	RageBot_HitScanningRadius = 1,
	RageBot_HitScanningLimit = false,
	RageBot_HitScanningLimitAmount = 128,

	RageBot_BlockShooting = true,
	RageBot_SpoofScope = false
}

local Miscellaneous = {
	WeaponMods_NoWeaponSway = false,
	WeaponMods_NoWalkSway = false,
	WeaponMods_InstantAim = false,
	WeaponMods_CustomMuzzleFlash = false,
	WeaponMods_MuzzleFlashColor = Color3.fromRGB(255, 150, 50),
	WeaponMods_MuzzleFlashSize = 1,

	SoundOverride_Shoot = false,
	SoundOverride_ShootSound = "Osu",
	SoundOverride_ShootVolume = 1,
	SoundOverride_Hit = false,
	SoundOverride_HitSound = "Skeet",
	SoundOverride_HitVolume = 1,


	KnifeAura_Enabled = false,
	KnifeAura_Part = "Best",
	KnifeAura_Range = 4.5,
	KnifeAura_LookAtTarget = false,
	KnifeAura_Wallbang = false,

	Movement_AntiAim = false,
	Movement_AntiAim_Yaw = false,
	Movement_AntiAim_YawMode = "Custom - Relative",
	Movement_AntiAim_YawAmount = 180,
	Movement_AntiAim_Pitch = false,
	Movement_AntiAim_PitchMode = "Custom - Relative",
	Movement_AntiAim_PitchAmount = 90,
	Movement_AntiAim_PitchSpeed = 5,
	Movement_AntiAim_Jitter = false,
	Movement_AntiAim_JitterAmount = 30,
	Movement_AntiAim_Spin = false,
	Movement_AntiAim_SpinDirection = "Right",
	Movement_AntiAim_SpinSpeed = 360,

	Movement_Speed = false,
	Movement_SpeedAmount = 50,
}

local Visuals = {
	ESPVisuals_MasterSwitch = false,
	ESPVisuals_PerformanceMode = false,
	ESPVisuals_MultiPointScale = 2,

	ESPVisuals_HighlightChams = false,
	ESPVisuals_HighlightChamColor = Color3.fromRGB(255, 0, 0),
	ESPVisuals_HighlightChamVisibleColor = Color3.fromRGB(0, 255, 0),
	ESPVisuals_HighlightChamStyle = "Solid",
	ESPVisuals_HighlightChamRendering = {Fill = true, Outline = true},
	ESPVisuals_HighlightChamOccluded = false,
	ESPVisuals_HighlightChamTransparency = 0,

	ESPVisuals_Boxes = false,
	ESPVisuals_BoxColor = Color3.new(1, 1, 1),
	ESPVisuals_BoxTransparency = 0,
	ESPVisuals_BoxStyle = "Full",
	ESPVisuals_BoxThickness = 1.5,

	ESPVisuals_Skeletons = false,
	ESPVisuals_SkeletonColor = Color3.new(1, 1, 1),
	ESPVisuals_SkeletonTransparency = 0,
	ESPVisuals_SkeletonThickness = 1.5,
	ESPVisuals_SkeletonHeadDot = false,

	ESPVisuals_Healthbars = false,
	ESPVisuals_HealthbarPosition = "Left",
	ESPVisuals_HealthbarColor = Color3.fromRGB(80, 255, 100),
	ESPVisuals_HealthbarTransparency = 0,
	ESPVisuals_HealthbarStyle = "Solid",
	ESPVisuals_HealthbarWidth = 3,

	ESPVisuals_ElementTags = false,
	ESPVisuals_ElementTagColor = Color3.new(1, 1, 1),
	ESPVisuals_ElementTagTransparency = 0,
	ESPVisuals_ElementTagElements = {Name = true, Health = true, Distance = true},
	ESPVisuals_ElementTagPosition = "Top",
	ESPVisuals_ElementTagSize = 13,

	ESPVisuals_Tracers = false,
	ESPVisuals_TracerColor = Color3.new(1, 1, 1),
	ESPVisuals_TracerTransparency = 0,
	ESPVisuals_TracerOrigin = "Bottom",
	ESPVisuals_TracerPart = "Torso",
	ESPVisuals_TracerThickness = 1,

	ESPVisuals_OffscreenArrows = false,
	ESPVisuals_OffscreenArrowColor = Color3.new(1, 1, 1),
	ESPVisuals_OffscreenArrowTransparency = 0,
	ESPVisuals_OffscreenArrowSize = 10,
	ESPVisuals_OffscreenArrowDistance = 180,
	ESPVisuals_OffscreenArrowFilled = true,

	Combat_LocalBulletTracers = false,
	Combat_LocalBulletTracerColor = Color3.fromRGB(255, 255, 255),
	Combat_LocalBulletTracerAlpha = 0.85,
	Combat_LocalBulletTracerType = "Beam",
	Combat_LocalBulletTracerFadeMode = "Width",
	Combat_LocalBulletTracerThickness = 3.5,
	Combat_LocalBulletTracerDuration = 0.55,

	Combat_EnemyBulletTracers = false,
	Combat_EnemyBulletTracerColor = Color3.fromRGB(255, 50, 50),
	Combat_EnemyBulletTracerAlpha = 0.85,
	Combat_EnemyBulletTracerType = "Beam",
	Combat_EnemyBulletTracerFadeMode = "Width",
	Combat_EnemyBulletTracerThickness = 3.5,
	Combat_EnemyBulletTracerDuration = 0.5,

	Combat_TeamBulletTracers = false,
	Combat_TeamBulletTracerColor = Color3.fromRGB(50, 255, 50),
	Combat_TeamBulletTracerAlpha = 0.85,
	Combat_TeamBulletTracerType = "Beam",
	Combat_TeamBulletTracerFadeMode = "Width",
	Combat_TeamBulletTracerThickness = 3.5,
	Combat_TeamBulletTracerDuration = 0.55,

	Combat_HitParticles = false,
	Combat_HitParticleEffect = "Snow",
	Combat_HitParticleAmount = 25,
	Combat_HitParticleSize = 1,
	Combat_HitParticleLifetime = 1,

	Combat_HitMarkers = false,
	Combat_HitMarkerColor = Color3.fromRGB(255, 255, 255),
	Combat_HitMarkerSize = 8,
	Combat_HitMarkerGap = 3,
	Combat_HitMarkerThickness = 1.5,
	Combat_HitMarkerDuration = 0.5,
	Combat_HitMarkerFadeInOutAnimation = true,
	Combat_HitMarkerSpin = false,
	Combat_HitMarkerSpinSpeed = 5,

	HitLogs_Enabled = false,
	HitLogs_ShowDamage = false,
	HitLogs_ShowDistance = false,
	HitLogs_ShowPart = true,

	World_ThirdPersonView = false,
	World_ThirdPersonViewDistance = 12,

	Lighting_Custom = false,
	Lighting_Ambient = Color3.fromRGB(150, 150, 150),
	Lighting_OutdoorAmbient = Color3.fromRGB(150, 150, 150),
	Lighting_ExposureCompensation = 0.5,
	Lighting_EnvironmentDiffuseScale = 0.5,
	Lighting_EnvironmentSpecularScale = 0.5,
	Lighting_ShadowSoftness = 0.5,

	Lighting_Bloom = false,
	Lighting_BloomIntensity = 1,
	Lighting_BloomSize = 24,
	Lighting_BloomThreshold = 2,

	Lighting_Flashlight = false,
	Lighting_FlashlightColor = Color3.fromRGB(177, 165, 165),
	Lighting_FlashlightBrightness = 4,
	Lighting_FlashlightRange = 60,
	Lighting_FlashlightAngle = 70,

	ViewModel_WeaponChams = false,
	ViewModel_WeaponChamsColor = Color3.fromRGB(170, 80, 255),
	ViewModel_WeaponChamsMaterial = "ForceField",
	ViewModel_WeaponChamsTransparency = 0.5,

	ViewModel_GloveChams = false,
	ViewModel_GloveChamsColor = Color3.fromRGB(170, 80, 255),
	ViewModel_GloveChamsMaterial = "ForceField",
	ViewModel_GloveChamsTransparency = 0.5,

	ViewModel_ArmChams = false,
	ViewModel_ArmChamsColor = Color3.fromRGB(170, 80, 255),
	ViewModel_ArmChamsMaterial = "ForceField",
	ViewModel_ArmChamsTransparency = 0.5,

	ViewModel_CustomOffset = false,
	ViewModel_OffsetX = 0,
	ViewModel_OffsetY = 0,
	ViewModel_OffsetZ = 0,

	ViewModel_CustomPitch = false,
	ViewModel_Pitch = 0,

	ViewModel_CustomYaw = false,
	ViewModel_Yaw = 0,

	ViewModel_CustomRoll = false,
	ViewModel_Roll = 0,

	ViewModel_WeaponSpin = false,
	ViewModel_SpinSpeed = 90
}

local Highlights = {}
local LocalEntity = EntityService.GetLocalEntity()

local PlayersModule = {
	Players = {},
	PlayerCache = {},
	EntityCache = {},
	Target = nil,
	RageTarget = nil,
	LastShot = -math.huge,
}

local VisibilityModule = {}
local ESPModule = {}
local FXModule = {
	Queue = {},
	Effects = {},
	NotifyQueue = {},
}

local WorldModule = {}
local ViewModelModule = {}
local WeaponModsModule = {Muzzles = setmetatable({}, {__mode = "k"})}
local TriggerBotModule = {Input = {}, PrimaryActions = setmetatable({}, {__mode = "k"}),}
local AimbotModule = {}
local SoundModule = {Hooked = setmetatable({}, {__mode = "k"})}
local KnifeAuraModule = {Input = {}, Handlers = setmetatable({}, {__mode = "k"})}

local MovementModule = {
	Key = {},
	NextSend = 0,
	Pending = false,
	Active = false,
	Started = 0,
	Epoch = 0,
}
local TeleportGuard = {Active = false}
local CombatModule = {}

local function IsPlaying(Player)
	local Client = GameService.LocalGameClient
	if Player then
		Client = GameService.GameClient.Get(Player)
	end

	local Room = Client and Client.Room
	return Room and Room.Mode ~= "Lobby" and (Player or GameService.IsGaming())
end

local BodyParts = {
	{"head", "Head"},
	{"torso", "Torso"}, {"body", "Torso"},
	{"arm", "Arms"}, {"hand", "Arms"}, {"shoulder", "Arms"}, {"elbow", "Arms"},
	{"leg", "Legs"}, {"foot", "Legs"}, {"thigh", "Legs"}, {"hip", "Legs"},
}

local function GetPartGroup(Entry, Part)
	if Part == Entry.Head or Entry.Head and Part:IsDescendantOf(Entry.Head) then
		return "Head"
	end

	if Part == Entry.Body or Entry.Body and Part:IsDescendantOf(Entry.Body) then
		return "Torso"
	end

	local Name = Part.Name:lower():gsub("[%s_%-]", "")
	for _,Pair in ipairs(BodyParts) do
		if string.find(Name, Pair[1], 1, true) then
			return Pair[2]
		end
	end
end

local ScanDirections, TwoPi, HalfPi, HalfPi2 = {Cardinal = {
	Vector3.xAxis, -Vector3.xAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.zAxis, -Vector3.zAxis
}, Sphere = {}}, math.pi * 2, math.pi * 0.5, math.pi * 0.499
for Index = 1, 16 do
	local Y, Angle = 1 - 2 * (Index - 0.5) / 16, Index * math.pi * (3 - math.sqrt(5))
	table.insert(ScanDirections.Sphere, Vector3.new(math.cos(Angle) * math.sqrt(1 - Y * Y), Y, math.sin(Angle) * math.sqrt(1 - Y * Y)))
end

function PlayersModule:Remove(Model)
	local Entry = self.PlayerCache[Model]
	if not Entry then
		return
	end

	for _,Connection in ipairs(Entry.Connections) do
		Connection:Disconnect()
	end

	if self.EntityCache[Entry.Entity] == Entry then
		self.EntityCache[Entry.Entity] = nil
	end

	local Entries = self.Players
	local Last = Entries[#Entries]
	Entries[Entry.Index] = Last
	Last.Index = Entry.Index
	Entries[#Entries] = nil
	self.PlayerCache[Model] = nil
end

function PlayersModule:RefreshParts(Entry)
	local Model, Entity = Entry.Model, Entry.Entity
	Entry.RenderModel = nil
	Entry.Root = Entity:GetRootPart() or Model:FindFirstChild("HumanoidRootPart")
	local Collider = Model:FindFirstChild("Collider")
	local Body = Entity:GetBodyPart()
	Entry.Head = Collider and Collider:FindFirstChild("Head", true) or Entity:GetHeadPart() or Model:FindFirstChild("Head")
	Entry.Body = Body or Model:FindFirstChild("BodyPart") or Model:FindFirstChild("UpperTorso") or Model:FindFirstChild("Torso")

	table.clear(Entry.Parts)
	if Entry.Head and Entry.Head:IsA("BasePart") then
		table.insert(Entry.Parts, Entry.Head)
	end

	if Entry.Body and Entry.Body:IsA("BasePart") and Entry.Body ~= Entry.Head then
		table.insert(Entry.Parts, Entry.Body)
	end

	for _,Part in ipairs(Collider and Collider:QueryDescendants("BasePart") or Model:QueryDescendants(">BasePart")) do
		if Part ~= Entry.Root and Part ~= Entry.Head and Part ~= Entry.Body then
			table.insert(Entry.Parts, Part)
		end
	end

	table.clear(Entry.PartGroup)
	for _,Part in ipairs(Entry.Parts) do
		Entry.PartGroup[Part] = GetPartGroup(Entry, Part)
	end
end

function PlayersModule:Add(Model, Entity)
	if not Model or not Model:IsA("Model") or not Model:IsDescendantOf(workspace) or Model == LocalCharacter or Entity == LocalEntity then
		return
	end

	local Previous = self.EntityCache[Entity]
	if Previous and Previous.Model ~= Model then
		self:Remove(Previous.Model)
	end

	local Entry = self.PlayerCache[Model]
	if Entry then
		if Entry.Entity ~= Entity then
			self.EntityCache[Entry.Entity] = nil
		end

		Entry.Entity = Entity
		Entry.Player = Players:GetPlayerFromCharacter(Model)
		self.EntityCache[Entity] = Entry

		self:RefreshParts(Entry)
		return Entry
	end

	Entry = {Model = Model, Entity = Entity, Player = Players:GetPlayerFromCharacter(Model), Parts = {}, PartGroup = {}, Connections = {}}

	Entry.Index = #self.Players + 1
	self.Players[Entry.Index] = Entry
	self.PlayerCache[Model] = Entry
	self.EntityCache[Entity] = Entry
	self:RefreshParts(Entry)

	local function Refresh(Object)
		if Entry.RefreshQueued or not (Object:IsA("BasePart") or Object:IsA("Model")) then
			return
		end

		Entry.RefreshQueued = true
		task.defer(function()
			Entry.RefreshQueued = false
			if self.PlayerCache[Model] == Entry then
				self:RefreshParts(Entry)
			end
		end)
	end

	Connect(Model.DescendantAdded, Refresh, Entry.Connections)
	Connect(Model.DescendantRemoving, Refresh, Entry.Connections)
	Connect(Model.AncestryChanged, function()
		if not Model:IsDescendantOf(workspace) then
			self:Remove(Model)
		end
	end, Entry.Connections)

	return Entry
end

function PlayersModule:AddEntity(Entity)
	if Entity.GetModel then
		self:Add(Entity:GetModel(), Entity)
	end
end

function PlayersModule:FindModel(Object)
	local Entity = EntityService.FetchEntity(Object.Parent)
	if Entity then
		self:AddEntity(Entity)
	end
end

function PlayersModule:Init()
	local function AddEntity(Entity)
		PlayersModule:AddEntity(Entity)
	end

	EntityService.Entity.Event.Created:Connect(AddEntity)
	EntityService.Entity.Event.Spawned:Connect(AddEntity)
	EntityService.Entity.Event.CustomModelChanged:Connect(AddEntity)
	EntityService.Entity.Event.Destroying:Connect(function(Entity)
		local Entry = PlayersModule.EntityCache[Entity]
		if Entry then
			PlayersModule:Remove(Entry.Model)
		end
	end)

	for _,Entity in EntityService.Entity.GetAll() do
		AddEntity(Entity)
	end

	workspace.DescendantAdded:Connect(function(Descendant)
		if Descendant:IsA("Humanoid") then
			PlayersModule:FindModel(Descendant)
		end
	end)

	for _,Object in ipairs(workspace:QueryDescendants("Humanoid")) do
		PlayersModule:FindModel(Object)
	end
end

local BulletTracersRaycastParams = RaycastParams.new()
VisibilityModule.Params = RaycastParams.new()
VisibilityModule.Params.RespectCanCollide = false
VisibilityModule.Params.FilterDescendantsInstances = {Camera}
VisibilityModule.CanSeeCache = {}

function VisibilityModule:Update()
	local Character = LocalCharacter
	if Character ~= self.Character then
		self.Character = Character
		self.Params.FilterDescendantsInstances = Character and {Character, Camera} or {Camera}
	end
	self.Params.CollisionGroup = LocalEntity:GetCollision("Attack") or Constant.CollisionGroup.Default
end

function VisibilityModule:CanHit(Entry, Position, Origin)
	local Result = workspace:Raycast(Origin, Position - Origin, self.Params)
	return not Result or Result.Instance:IsDescendantOf(Entry.Model) or EntityService.FetchEntity(Result.Instance) == Entry.Entity
end

function VisibilityModule:CacheMultiPoint()
	local Directions = {}
	for Index = 1, Visuals.ESPVisuals_MultiPointScale do
		local Y, Angle = (2 * Index - 1) / Visuals.ESPVisuals_MultiPointScale - 1, (Index - 1) * 2.399963229728653
		Directions[Index] = Vector3.new(math.cos(Angle) * math.sqrt(1 - Y * Y), Y, -math.sin(Angle) * math.sqrt(1 - Y * Y))
	end
	self.Directions, self.Offsets = Directions, {}
	table.clear(self.CanSeeCache)
end

function VisibilityModule:CanSee(Entry, Part)
	local Cached = self.CanSeeCache[Part]
	if Cached ~= nil then
		return Cached
	end

	local Origin, Frame = Camera.CFrame.Position, Part.CFrame
	local Center = self:CanHit(Entry, Frame.Position, Origin)
	self.CanSeeCache[Part] = Center
	if Center then
		return true
	end

	local Delta = Frame:VectorToObjectSpace(Origin - Frame.Position)
	local Magnitude = Delta.Magnitude
	if Magnitude <= 1e-6 then
		return false
	end

	local Size = Part.Size
	local Directions, Offsets = self.Directions, self.Offsets[Size]
	if not Offsets then
		Offsets = {{}, {}}
		for Index, Direction in ipairs(Directions) do
			Offsets[1][Index], Offsets[2][Index] = Direction * Size * 0.25, Direction * Size * 0.5
		end
		self.Offsets[Size] = Offsets
	end

	for Layer = 2, Magnitude <= 2.327906827477306 and 1 or 2, -1 do
		for Index, Direction in ipairs(Directions) do
			if Direction:Dot(Delta) > 0 and self:CanHit(Entry, Frame:PointToWorldSpace(Offsets[Layer][Index]), Origin) then
				self.CanSeeCache[Part] = true
				return true
			end
		end
	end

	self.CanSeeCache[Part] = false
	return false
end

function VisibilityModule:ScanPart(Entry, Part, Origin, Prefix, WallCheck, Limit)
	if not Part or not Part:IsDescendantOf(Entry.Model) then
		return
	end

	local Position = Part.Position
	if not WallCheck or self:CanHit(Entry, Position, Origin) then
		return Position, true
	end

	if not Aiming[Prefix .. "HitScanning"] then
		return Position, false
	end

	local HalfSize = Part.Size * 0.49
	local Radius = Aiming[Prefix .. "HitScanningRadius"]
	local Size = Vector3.new(math.min(HalfSize.X, Radius), math.min(HalfSize.Y, Radius), math.min(HalfSize.Z, Radius))
	for _,Direction in ipairs(ScanDirections[Aiming[Prefix .. "HitScanningMode"]]) do
		if Limit.Remaining <= 0 then
			break
		end
		Limit.Remaining -= 1

		local Point = Part.CFrame:PointToWorldSpace(Direction * Size)
		if self:CanHit(Entry, Point, Origin) then
			return Point, true
		end
	end
	return Position, false
end

function VisibilityModule:SelectPart(Entry, Selection, Origin, Prefix, WallCheck, ScanLimit)
	if Selection == "Head" or Selection == "Torso" or Selection == "Best" and not WallCheck then
		local Part = Selection == "Torso" and Entry.Body or Selection == "Head" and Entry.Head or Entry.Head or Entry.Body
		return Part, self:ScanPart(Entry, Part, Origin, Prefix, WallCheck, ScanLimit)
	end

	local BestPart, BestPosition, BestVisible, BestScore
	for _,Part in ipairs(Entry.Parts) do
		local Score
		if Selection ~= "Best" then
			local Screen, OnScreen = Camera:WorldToViewportPoint(Part.Position)
			if not OnScreen then
				continue
			end

			Score = (Vector2.new(Screen.X, Screen.Y) - ScreenCenter).Magnitude
			if BestScore and Score >= BestScore and (not WallCheck or BestVisible) then
				continue
			end
		end

		local Position, Visible = self:ScanPart(Entry, Part, Origin, Prefix, WallCheck, ScanLimit)
		if Visible or not BestPart or Selection ~= "Best" and not BestVisible and Score < BestScore then
			BestPart, BestPosition, BestVisible, BestScore = Part, Position, Visible, Score
		end

		if Selection == "Best" and Visible then
			break
		end
	end

	return BestPart, BestPosition, BestVisible
end

function VisibilityModule:IsValid(Entry, ForceFieldCheck)
	if not Entry.Model.Parent or Entry.Model == LocalCharacter or not Entry.Entity:IsAlive() or not IsPlaying(Entry.Entity.Instance) or Entry.Entity.World ~= LocalEntity.World or LocalEntity:IsFriendly(Entry.Entity) then
		return
	end

	if not ForceFieldCheck then
		return true
	end

	if Entry.Entity:HasFlag(Entry.Entity.Flag.Protecting, Entry.Entity.Flag.Undamageable) then
		return
	end

	return not Entry.Model:FindFirstChildOfClass("ForceField")
end

function PlayersModule:GetTarget(Rage, Origin)
	if not IsPlaying() or not LocalEntity:IsAlive() then
		return
	end

	local Prefix = Rage and "RageBot_" or "Aimbot_"
	if not Origin then
		Origin = (Rage or Aiming.Aimbot_Type == "Silent") and CameraController.GetSafeCombatOrigin(false).Position or Camera.CFrame.Position
	end

	local MaxDistance = (Rage or Aiming.Aimbot_Type == "Silent") and GameConfig.Combat.BulletMaxDistance
	local WallCheck = Rage or Aiming.Aimbot_WallCheck
	local Selection = Aiming[Prefix .. "Part"]
	local ScanLimit = {Remaining = Aiming[Prefix .. "HitScanningLimit"] and Aiming[Prefix .. "HitScanningLimitAmount"] or math.huge}
	local Best, BestScore = nil, math.huge
	for _,Entry in ipairs(self.Players) do
		if not VisibilityModule:IsValid(Entry, Rage or Aiming.Aimbot_ForceFieldCheck) then
			continue
		end

		local Root = Entry.Root or Entry.Body or Entry.Head
		if not Root or MaxDistance and (Root.Position - Origin).Magnitude > MaxDistance then
			continue
		end

		local Part, Position, Visible = VisibilityModule:SelectPart(Entry, Selection, Origin, Prefix, WallCheck, ScanLimit)
		if not Position or WallCheck and not Visible and (Rage or Aiming.Aimbot_WallCheckAction == "Ignore Target") then
			continue
		end

		local Score
		if Rage then
			Score = (Position - Origin).Magnitude
		else
			local Screen, OnScreen = Camera:WorldToViewportPoint(Position)
			if not OnScreen then
				continue
			end

			Score = (Vector2.new(Screen.X, Screen.Y) - ScreenCenter).Magnitude
			if Score > Aiming.Aimbot_FOVCircleRadius then
				continue
			end
		end

		if Score < BestScore then
			BestScore = Score
			Best = {Entry = Entry, Part = Part, Position = Position, Visible = Visible, Origin = Origin}
		end
	end

	return Best
end

local BodyPartNames, SkeletonBones, BoxCorners = {
	"Head", "UpperTorso", "LowerTorso",
	"LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"
}, {
	{"Head", "UpperTorso", "LowerTorso"},
	{"UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"},
	{"UpperTorso", "RightUpperArm", "RightLowerArm", "RightHand"},
	{"LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot"},
	{"LowerTorso", "RightUpperLeg", "RightLowerLeg", "RightFoot"}
}, {Vector2.new(1, 1), Vector2.new(-1, 1), Vector2.new(1, -1), Vector2.new(-1, -1)}

ESPModule.CornerCache, ESPModule.DepthCache = table.create(8), table.create(8)
ESPModule.Edges = {{1, 2}, {1, 3}, {2, 4}, {3, 4}, {5, 6}, {5, 7}, {6, 8}, {7, 8}, {1, 5}, {2, 6}, {3, 7}, {4, 8}}
ESPModule.BoundsCache = {MinX = 0, MinY = 0, MaxX = 0, MaxY = 0, HasBounds = false}
ESPModule.ElementTagCache, ESPModule.FrameCounter = {}, 0

function ESPModule:GetRenderParts(Entry)
	local Controller = Entry.Entity.Controller
	local Model = Controller and Controller:GetCurrentModel() or Entry.Model
	if Entry.RenderModel ~= Model then
		Entry.RenderModel, Entry.RenderParts, Entry.HighlightModel = Model, {}, Model
		for _,Name in ipairs(BodyPartNames) do
			local Part = Model:FindFirstChild(Name, true)
			if Part and Part:IsA("BasePart") then
				Entry.RenderParts[Name] = Part
			end
		end
	end
	return Entry.RenderParts
end

function ESPModule:CacheBounds(Position)
	local Screen = Camera:WorldToViewportPoint(Position)
	local X, Y = Screen.X, Screen.Y
	local BoundsCache = self.BoundsCache
	if X < BoundsCache.MinX then
		BoundsCache.MinX = X
	end
	if Y < BoundsCache.MinY then
		BoundsCache.MinY = Y
	end
	if X > BoundsCache.MaxX then
		BoundsCache.MaxX = X
	end
	if Y > BoundsCache.MaxY then
		BoundsCache.MaxY = Y
	end
	BoundsCache.HasBounds = true
end

function ESPModule:CachePartBounds(Frame, LookVector, CameraPosition, Size)
	local Half = Size * 0.5
	local Direction = Frame:VectorToObjectSpace(LookVector)
	local Center = (Frame.Position - CameraPosition):Dot(LookVector)
	local Radius = math.abs(Direction.X) * Half.X + math.abs(Direction.Y) * Half.Y + math.abs(Direction.Z) * Half.Z
	if Center + Radius < 0.5 then
		return
	end

	local NeedsClipping = Center - Radius < 0.5
	local Count = 0
	local CornerCache, DepthCache = self.CornerCache, self.DepthCache
	for X = -Half.X, Half.X, Half.X * 2 do
		for Y = -Half.Y, Half.Y, Half.Y * 2 do
			for Z = -Half.Z, Half.Z, Half.Z * 2 do
				local Offset = Vector3.new(X, Y, Z)
				local Position = Frame * Offset
				if NeedsClipping then
					Count += 1
					local Depth = Center + Offset:Dot(Direction)
					CornerCache[Count], DepthCache[Count] = Position, Depth
					if Depth >= 0.5 then
						self:CacheBounds(Position)
					end
				else
					self:CacheBounds(Position)
				end
			end
		end
	end

	if NeedsClipping then
		for _,Edge in ipairs(self.Edges) do
			local A, B = Edge[1], Edge[2]
			local DepthA, DepthB = DepthCache[A], DepthCache[B]
			if (DepthA < 0.5) ~= (DepthB < 0.5) then
				self:CacheBounds(CornerCache[A]:Lerp(CornerCache[B], (0.5 - DepthA) / (DepthB - DepthA)))
			end
		end
	end
end

function ESPModule:Update()
	self.FrameCounter += 1
	if Visuals.ESPVisuals_PerformanceMode and self.FrameCounter % 4 == 3 then
		self.FrameCounter = 0
		return
	end

	local Enabled = Visuals.ESPVisuals_MasterSwitch and IsPlaying()
	if not Enabled then
		for _,Entry in ipairs(PlayersModule.Players) do
			Entry.HighlightEnabled = false
		end
		return
	end

	table.clear(VisibilityModule.CanSeeCache)

	local CameraFrame = Camera.CFrame
	local CameraPosition, LookVector = CameraFrame.Position, CameraFrame.LookVector
	local AimbotTarget = PlayersModule.Target
	local TracerOrigin = Visuals.ESPVisuals_TracerOrigin
	local TracerFrom = Visuals.ESPVisuals_Tracers and Vector2.new(ScreenCenter.X, TracerOrigin == "Top" and 0 or TracerOrigin == "Center" and ScreenCenter.Y or ScreenCenter.Y * 2)
	local ArrowRight, ArrowForward, ArrowSize, ArrowRadius
	if Visuals.ESPVisuals_OffscreenArrows then
		local RightVector = CameraFrame.RightVector
		ArrowRight = Vector3.new(RightVector.X, 0, RightVector.Z)
		if ArrowRight.Magnitude < 0.001 then
			ArrowRight = Vector3.new(-LookVector.Z, 0, LookVector.X)
		end
		ArrowRight = ArrowRight.Unit
		ArrowForward = Vector3.new(ArrowRight.Z, 0, -ArrowRight.X)
		local Half = math.min(ScreenCenter.X, ScreenCenter.Y)
		ArrowSize = math.min(Visuals.ESPVisuals_OffscreenArrowSize, Half / 1.5)
		ArrowRadius = math.clamp(Visuals.ESPVisuals_OffscreenArrowDistance, 0, Half - ArrowSize * 1.2)
	end

	for _,Entry in ipairs(PlayersModule.Players) do
		local Part = VisibilityModule:IsValid(Entry, false) and (Entry.Root or Entry.Body or Entry.Head)
		Entry.HighlightEnabled = Visuals.ESPVisuals_HighlightChams and not not Part
		if not Part then
			continue
		end

		local _,OnScreen = Camera:WorldToViewportPoint(Part.Position)
		if Visuals.ESPVisuals_HighlightChams then
			local RenderParts = self:GetRenderParts(Entry)
			local Color = Visuals.ESPVisuals_HighlightChamColor
			if Visuals.ESPVisuals_HighlightChamStyle == "Visible" then
				local CheckParts = next(RenderParts) and RenderParts or Entry.Parts
				for _,RenderPart in next, CheckParts do
					if VisibilityModule:CanSee(Entry, RenderPart) then
						Color = Visuals.ESPVisuals_HighlightChamVisibleColor
						break
					end
				end
			end
			Entry.HighlightColor = Color
		end

		if not OnScreen and Visuals.ESPVisuals_OffscreenArrows then
			local Offset = Part.Position - CameraPosition
			local Direction = Vector2.new(Offset:Dot(ArrowRight), -Offset:Dot(ArrowForward))
			local Magnitude = Direction.Magnitude
			Direction = Magnitude > 0.001 and Direction / Magnitude or Vector2.new(0, -1)

			local Center = ScreenCenter + Direction * ArrowRadius
			local Back = Center - Direction * (ArrowSize * 0.5)
			local Side = Vector2.new(-Direction.Y, Direction.X) * (ArrowSize * 0.6)
			ImDrawing.Triangle(Visuals.ESPVisuals_OffscreenArrowFilled, Center + Direction * ArrowSize, Back + Side, Back - Side, Visuals.ESPVisuals_OffscreenArrowColor, 1, 1 - Visuals.ESPVisuals_OffscreenArrowTransparency)
		end

		local Left, Top, Right, Bottom
		if Visuals.ESPVisuals_Boxes or Visuals.ESPVisuals_Healthbars or Visuals.ESPVisuals_ElementTags then
			local Parts = self:GetRenderParts(Entry)
			local BoundsCache = self.BoundsCache
			BoundsCache.MinX, BoundsCache.MinY = math.huge, math.huge
			BoundsCache.MaxX, BoundsCache.MaxY = -math.huge, -math.huge
			BoundsCache.HasBounds = false

			for _,Name in ipairs(BodyPartNames) do
				local RenderPart = Parts[Name]
				if RenderPart then
					self:CachePartBounds(RenderPart.CFrame, LookVector, CameraPosition, RenderPart.Size)
				end
			end

			if BoundsCache.HasBounds and BoundsCache.MaxX >= 0 and BoundsCache.MaxY >= 0 and BoundsCache.MinX <= ViewportSizeX and BoundsCache.MinY <= ViewportSizeY then
				local BoundsLeft, BoundsRight = math.max(BoundsCache.MinX - 2, 0), math.min(BoundsCache.MaxX + 2, ViewportSizeX)
				local BoundsTop, BoundsBottom = math.max(BoundsCache.MinY - 2, 0), math.min(BoundsCache.MaxY + 2, ViewportSizeY)
				if BoundsRight > BoundsLeft and BoundsBottom > BoundsTop then
					Left, Top, Right, Bottom = BoundsLeft, BoundsTop, BoundsRight, BoundsBottom
				end
			end
		end

		if Left then
			if Visuals.ESPVisuals_Boxes then
				local Color, Width, Opacity = Visuals.ESPVisuals_BoxColor, Visuals.ESPVisuals_BoxThickness, 1 - Visuals.ESPVisuals_BoxTransparency
				if Visuals.ESPVisuals_BoxStyle == "Full" then
					ImDrawing.Box(false, Vector2.new(Left, Top), Vector2.new(Right - Left, Bottom - Top), Color, Width, Opacity)
				else
					local Length = math.min(Right - Left, Bottom - Top) * 0.25
					for _,Corner in ipairs(BoxCorners) do
						local CornerX, CornerY = Corner.X, Corner.Y
						local Point = Vector2.new(CornerX == 1 and Left or Right, CornerY == 1 and Top or Bottom)
						ImDrawing.Line(Point, Point + Vector2.new(Length * CornerX, 0), Color, Width, Opacity)
						ImDrawing.Line(Point, Point + Vector2.new(0, Length * CornerY), Color, Width, Opacity)
					end
				end
			end

			if Visuals.ESPVisuals_Healthbars then
				local Entity = Entry.Entity
				local Current, Max = Entity.Health, Entity.MaxHealth
				local Ratio = Max > 0 and math.clamp(Current / Max, 0, 1) or 0

				local Position = Visuals.ESPVisuals_HealthbarPosition
				local Thickness = Visuals.ESPVisuals_HealthbarWidth
				local Horizontal = Position == "Top" or Position == "Bottom"

				local Length = math.max(6, math.floor(Horizontal and Right - Left or Bottom - Top))
				local Width, Height = Horizontal and Length or Thickness, Horizontal and Thickness or Length
				local Point = Vector2.new(math.floor(
					Horizontal and Left or Position == "Left" and Left - Thickness - 3 or Right + 3
				), math.floor(Horizontal and (Position == "Top" and Top - Thickness - 3 or Bottom + 3) or Top))

				local Opacity = 1 - Visuals.ESPVisuals_HealthbarTransparency
				ImDrawing.Box(true, Point, Vector2.new(Width, Height), Color3.new(), 1, Opacity, 1)

				if Ratio > 0 then
					local FillHeight = Horizontal and Height - 2 or math.max(1, math.floor((Height - 2) * Ratio))
					ImDrawing.Box(true, Point + Vector2.new(1, Horizontal and 1 or Height - FillHeight - 1), Vector2.new(Horizontal and math.max(1, math.floor((
						Width - 2
					) * Ratio)) or Width - 2, FillHeight), Visuals.ESPVisuals_HealthbarStyle == "Health" and Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(
						60, 255, 60
					), Ratio) or Visuals.ESPVisuals_HealthbarColor, 1, Opacity, 2)
				end
			end

			if Visuals.ESPVisuals_ElementTags then
				local Elements = Visuals.ESPVisuals_ElementTagElements
				local ElementTagCache = self.ElementTagCache
				table.clear(ElementTagCache)

				if Elements.Name then
					table.insert(ElementTagCache, Entry.Player and Entry.Player.DisplayName or Entry.Model.Name)
				end

				if Elements.Health then
					table.insert(ElementTagCache, string.format("[%d health]", Entry.Entity.Health))
				end

				if Elements.Distance then
					table.insert(ElementTagCache, string.format("[%d studs]", (Part.Position - CameraPosition).Magnitude))
				end

				local Weapon = Elements.Weapon and CombatService.GetCurrentWeapon(Entry.Entity)
				if Weapon then
					table.insert(ElementTagCache, "[" .. Weapon.Name .. "]")
				end

				if #ElementTagCache > 0 then
					local Size = math.floor(Visuals.ESPVisuals_ElementTagSize * (0.75 + math.min(1, (Bottom - Top) / 100) * 0.25) + 0.5)
					local Position = Visuals.ESPVisuals_ElementTagPosition
					local Side = Position == "Left" or Position == "Right"
					local Text = table.concat(ElementTagCache, Side and "\n" or " ")
					local Width, Height = Library:GetTextBounds(Text, Enum.Font.Arimo, Size)
					local Padding = Visuals.ESPVisuals_Healthbars and Visuals.ESPVisuals_HealthbarPosition == Position and Visuals.ESPVisuals_HealthbarWidth + 6 or 3
					local X, Y = (Left + Right) * 0.5, Position == "Bottom" and Bottom + Padding or Top - Height - Padding
					if Side then
						X, Y = Position == "Left" and Left - Padding - Width * 0.5 or Right + Padding + Width * 0.5, (Top + Bottom - Height) * 0.5
					end
					ImDrawing.Text(Vector2.new(X, Y), Text, Visuals.ESPVisuals_ElementTagColor, Size, 1 - Visuals.ESPVisuals_ElementTagTransparency)
				end
			end
		end

		if Visuals.ESPVisuals_Skeletons then
			local Parts = self:GetRenderParts(Entry)
			for _,Bones in ipairs(SkeletonBones) do
				for Index = 1, #Bones - 1 do
					local From, To = Parts[Bones[Index]], Parts[Bones[Index + 1]]
					if From and To then
						local A, B = From.Position, To.Position
						local AScreen, BScreen = Camera:WorldToViewportPoint(A), Camera:WorldToViewportPoint(B)
						local AZ, BZ = AScreen.Z, BScreen.Z
						if AZ < 0.01 and BZ < 0.01 then
							continue
						end

						if AZ < 0.01 then
							A = A:Lerp(B, (0.01 - AZ) / (BZ - AZ))
							AScreen = Camera:WorldToViewportPoint(A)
						elseif BZ < 0.01 then
							B = B:Lerp(A, (0.01 - BZ) / (AZ - BZ))
							BScreen = Camera:WorldToViewportPoint(B)
						end

						local FromPoint, ToPoint = Vector2.new(AScreen.X, AScreen.Y), Vector2.new(BScreen.X, BScreen.Y)
						if FromPoint.X < 0 or FromPoint.X > ViewportSizeX or FromPoint.Y < 0 or FromPoint.Y > ViewportSizeY or ToPoint.X < 0 or ToPoint.X > ViewportSizeX or ToPoint.Y < 0 or ToPoint.Y > ViewportSizeY then
							local Delta = ToPoint - FromPoint
							local Start, Finish = 0, 1
							if Delta.X == 0 then
								if FromPoint.X < 0 or FromPoint.X > ViewportSizeX then
									continue
								end
							else
								local _Left, _Right = -FromPoint.X / Delta.X, (ViewportSizeX - FromPoint.X) / Delta.X
								Start, Finish = math.max(Start, math.min(_Left, _Right)), math.min(Finish, math.max(_Left, _Right))
							end

							if Delta.Y == 0 then
								if FromPoint.Y < 0 or FromPoint.Y > ViewportSizeY then
									continue
								end
							else
								local _Top, _Bottom = -FromPoint.Y / Delta.Y, (ViewportSizeY - FromPoint.Y) / Delta.Y
								Start, Finish = math.max(Start, math.min(_Top, _Bottom)), math.min(Finish, math.max(_Top, _Bottom))
							end

							if Start > Finish then
								continue
							end

							FromPoint, ToPoint = FromPoint + Delta * Start, FromPoint + Delta * Finish
						end

						ImDrawing.Line(FromPoint, ToPoint, Visuals.ESPVisuals_SkeletonColor, Visuals.ESPVisuals_SkeletonThickness, 1 - Visuals.ESPVisuals_SkeletonTransparency)
					end
				end
			end

			local Head = Parts.Head
			if Head and Visuals.ESPVisuals_SkeletonHeadDot then
				local Screen, _OnScreen = Camera:WorldToViewportPoint(Head.Position)
				if _OnScreen then
					ImDrawing.Circle(true, Vector2.new(Screen.X, Screen.Y), 2.5, Visuals.ESPVisuals_SkeletonColor, 1, 1 - Visuals.ESPVisuals_SkeletonTransparency)
				end
			end
		end

		if Visuals.ESPVisuals_Tracers and not (AimbotTarget and AimbotTarget.Entry == Entry and Aiming.Aimbot_TargetTracer) then
			local Head = Entry.Head
			local Position = (Visuals.ESPVisuals_TracerPart == "Head" and Head or Entry.Body or Part).Position
			if Visuals.ESPVisuals_TracerPart == "Neck" and Head then
				Position = Head.CFrame:PointToWorldSpace(Vector3.new(0, -Head.Size.Y * 0.5, 0))
			end

			local Screen, TracerOnScreen = Camera:WorldToViewportPoint(Position)
			if TracerOnScreen then
				ImDrawing.Line(TracerFrom, Vector2.new(Screen.X, Screen.Y), Visuals.ESPVisuals_TracerColor, Visuals.ESPVisuals_TracerThickness, 1 - Visuals.ESPVisuals_TracerTransparency)
			end
		end
	end
end

local ParticleEffects = {
	Snow = {
		Lifetime = NumberRange.new(0.3, 0.6),
		Speed = NumberRange.new(6, 12),
		Drag = 3,
		Acceleration = Vector3.new(0, -6, 0),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)}),
		Color = ColorSequence.new(Color3.fromRGB(235, 242, 255))
	},
	Sparks = {
		Lifetime = NumberRange.new(0.3, 0.5),
		Speed = NumberRange.new(12, 20),
		Drag = 1,
		Acceleration = Vector3.new(0, -10, 0),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0.2)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		Color = ColorSequence.new(Color3.fromRGB(255, 180, 60))
	},
	Embers = {
		Lifetime = NumberRange.new(0.5, 0.9),
		Speed = NumberRange.new(8, 16),
		Drag = 2,
		Acceleration = Vector3.new(0, 4, 0),
		Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}),
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		Color = ColorSequence.new(Color3.fromRGB(255, 120, 30))
	}
}

function FXModule:Init()
	EntityService.Entity.Event.Damaged:Connect(function(Damager, Victim,_,Damage, Args)
		if Damager == LocalEntity then
			local Entry = PlayersModule.EntityCache[Victim]
			if Entry and (Visuals.Combat_HitMarkers or Visuals.Combat_HitParticles or Visuals.HitLogs_Enabled) then
				local Part = Args and Args.Headshot and Entry.Head or Entry.Body or Entry.Root or Entry.Head
				if Part then
					table.insert(FXModule.Queue, {Kind = "Hit", Name = Entry.Model.Name, Damage = Damage, Part = Args and Args.Headshot and "Head" or "Body", Position = Part.Position})
				end
			end
		end
	end)

	ns__hooktablefunction(CombatComponents.Shootable, "BroadcastShooted", function(Original, self, Payload, ...)
		if Visuals.Combat_LocalBulletTracers and self:GetHolderEntity() == LocalEntity and type(Payload) == "table" and type(Payload.Bullets) == "table" then
			BulletTracersRaycastParams.CollisionGroup = Payload.Collision or Constant.CollisionGroup.Default
			BulletTracersRaycastParams.RespectCanCollide = false
			local Filter = {}

			local WorkspaceRoot = LocalEntity:GetWorkspaceRoot()
			if WorkspaceRoot then
				table.insert(Filter, WorkspaceRoot)
			end

			if LocalCharacter then
				table.insert(Filter, LocalCharacter)
			end

			table.insert(Filter, Camera)
			BulletTracersRaycastParams.FilterDescendantsInstances = Filter

			local Start, Muzzles = Payload.Start, (Settings.IsFirstPersonCamera() and Payload.CustomFPStart or Payload.CustomStart) or Payload.CustomFPStart or Payload.CustomStart
			for Index, Bullet in ipairs(Payload.Bullets) do
				local Direction = Bullet.Direction
				if typeof(Direction) == "Vector3" then
					local MaxDistance = Bullet.Distance or GameConfig.Combat.BulletMaxDistance
					local Hit = workspace:Raycast(Start, Direction * MaxDistance, BulletTracersRaycastParams)
					table.insert(FXModule.Queue, {Kind = "Shot", From = (Muzzles and Muzzles[1]) and Muzzles[(Index - 1) % #Muzzles + 1] or Start, To = Hit and Hit.Position or Start + Direction * MaxDistance, Prefix = "Combat_LocalBullet"})
				end
			end
		end
		return Original(self, Payload, ...)
	end)

	ns__hooktablefunction(VisualComponents.Bullet, "SpawnBullet", function(Original, self, Time, Start, Origin, Stop, Args, Hit, Params)
		local Entity = self.Entity
		if Entity and Entity ~= LocalEntity then
			local Prefix = LocalEntity:IsFriendly(Entity) and "Combat_TeamBullet" or "Combat_EnemyBullet"
			if Visuals[Prefix .. "Tracers"] then
				table.insert(FXModule.Queue, {Kind = "Shot", From = Origin, To = Stop, Prefix = Prefix})
			end
		end
		return Original(self, Time, Start, Origin, Stop, Args, Hit, Params)
	end)
end

function FXModule:Update()
	local Queue, Effects = self.Queue, self.Effects
	for _,Event in ipairs(Queue) do
		if Event.Kind == "Shot" then
			local Prefix = Event.Prefix
			if Visuals[Prefix .. "Tracers"] then
				local Anchor = Protected[Instance.new("Part")]
				Anchor.Anchored, Anchor.CanCollide, Anchor.CanTouch, Anchor.CanQuery, Anchor.Transparency = true, false, false, false, 1
				Anchor.Size, Anchor.CFrame, Anchor.Parent = Vector3.one * 0.01, CFrame.identity, workspace

				local From, To = Protected[Instance.new("Attachment")], Protected[Instance.new("Attachment")]
				From.Position, To.Position = Event.From, Event.To
				From.Parent, To.Parent = Anchor, Anchor

				local Beam = Protected[Instance.new("Beam")]
				Beam.Attachment0, Beam.Attachment1, Beam.FaceCamera = From, To, true
				Beam.TextureMode, Beam.TextureLength, Beam.LightEmission = Enum.TextureMode.Wrap, 30, 1

				local Wavy = Visuals[Prefix .. "TracerType"] == "Wavy Beam"
				local Width = Visuals[Prefix .. "TracerThickness"] * (Wavy and 1 or 0.05)
				local Opacity = Visuals[Prefix .. "TracerAlpha"]
				Beam.Texture = Wavy and "rbxassetid://446111271" or ""
				Beam.Width0, Beam.Width1 = Width, Width
				Beam.Color, Beam.Transparency = ColorSequence.new(Visuals[Prefix .. "TracerColor"]), NumberSequence.new(1 - Opacity)
				Beam.Parent = Anchor
				table.insert(Effects, {Kind = "Tracer", Model = Anchor, Beam = Beam, Width = Width, Opacity = Opacity, FadeMode = Visuals[Prefix .. "TracerFadeMode"], Duration = Visuals[Prefix .. "TracerDuration"], Started = os.clock()})
			end
		elseif Event.Kind == "Hit" then
			if Visuals.HitLogs_Enabled then
				local Text = "Hit " .. Event.Name
				if Visuals.HitLogs_ShowPart then
					Text ..= " in the " .. Event.Part
				end

				if Visuals.HitLogs_ShowDamage then
					Text ..= string.format(" for %d damage", Event.Damage)
				end

				if Visuals.HitLogs_ShowDistance then
					Text ..= string.format(" [%d studs]", (Event.Position - Camera.CFrame.Position).Magnitude)
				end

				table.insert(self.NotifyQueue, Text)
			end

			if Visuals.Combat_HitMarkers then
				table.insert(Effects, {Kind = "Marker", Position = Event.Position, Duration = Visuals.Combat_HitMarkerDuration, Started = os.clock()})
			end

			if Visuals.Combat_HitParticles then
				local Anchor = Protected[Instance.new("Part")]
				Anchor.Anchored, Anchor.CanCollide, Anchor.CanQuery, Anchor.CanTouch, Anchor.Transparency = true, false, false, false, 1
				Anchor.Size = Vector3.one * 0.1
				Anchor.Position, Anchor.Parent = Event.Position, workspace

				local Emitter = Protected[Instance.new("ParticleEmitter")]
				Emitter.Texture, Emitter.Rate = "rbxasset://textures/particles/sparkles_main.dds", 0

				local Preset = ParticleEffects[Visuals.Combat_HitParticleEffect]
				for Property, Value in next, Preset do
					Emitter[Property] = Value
				end

				local Keypoints = {}
				for _,Point in ipairs(Preset.Size.Keypoints) do
					table.insert(Keypoints, NumberSequenceKeypoint.new(Point.Time, Point.Value * Visuals.Combat_HitParticleSize, Point.Envelope * Visuals.Combat_HitParticleSize))
				end

				Emitter.Size = NumberSequence.new(Keypoints)
				Emitter.Lifetime = NumberRange.new(Preset.Lifetime.Min * Visuals.Combat_HitParticleLifetime, Preset.Lifetime.Max * Visuals.Combat_HitParticleLifetime)
				Emitter.SpreadAngle, Emitter.Parent = Vector2.new(180, 180), Anchor
				Emitter:Emit(Visuals.Combat_HitParticleAmount)
				Debris:AddItem(Anchor, Emitter.Lifetime.Max + 0.1)
			end
		end
	end
	table.clear(Queue)

	local Now = os.clock()
	for Index = #Effects, 1, -1 do
		local Effect = Effects[Index]
		local Elapsed = Now - Effect.Started
		local Alpha = math.clamp(Elapsed / Effect.Duration, 0, 1)
		if Alpha >= 1 then
			if Effect.Model then
				Effect.Model:Destroy()
			end
			table.remove(Effects, Index)
		elseif Effect.Kind == "Tracer" then
			if Effect.FadeMode == "Width" then
				Effect.Beam.Width0, Effect.Beam.Width1 = Effect.Width * (1 - Alpha), Effect.Width * (1 - Alpha)
			else
				Effect.Beam.Transparency = NumberSequence.new(1 - Effect.Opacity * (1 - Alpha))
			end
		elseif Effect.Kind == "Marker" then
			local Screen, OnScreen = Camera:WorldToViewportPoint(Effect.Position)
			if OnScreen then
				local _Screen, Opacity, Angle = Vector2.new(Screen.X, Screen.Y), Visuals.Combat_HitMarkerFadeInOutAnimation and math.min(Elapsed / 0.08, (
					Effect.Duration - Elapsed
				) / 0.1, 1) or 1, Visuals.Combat_HitMarkerSpin and Elapsed * Visuals.Combat_HitMarkerSpinSpeed or 0
				local Cosine, Sine = math.cos(Angle), math.sin(Angle)
				for X = -1, 1, 2 do
					for Y = -1, 1, 2 do
						local Direction = Vector2.new(X * Cosine - Y * Sine, X * Sine + Y * Cosine)
						ImDrawing.Line(_Screen + Direction * Visuals.Combat_HitMarkerSize, _Screen + Direction * Visuals.Combat_HitMarkerGap, Visuals.Combat_HitMarkerColor, Visuals.Combat_HitMarkerThickness, Opacity)
					end
				end
			end
		end
	end
end

local LightingProperties = {
	Ambient = "Lighting_Ambient", OutdoorAmbient = "Lighting_OutdoorAmbient", ExposureCompensation = "Lighting_ExposureCompensation",
	EnvironmentDiffuseScale = "Lighting_EnvironmentDiffuseScale", EnvironmentSpecularScale = "Lighting_EnvironmentSpecularScale", ShadowSoftness = "Lighting_ShadowSoftness"
}

function WorldModule:Init()
	local Bloom = Protected[Instance.new("BloomEffect")]
	Bloom.Enabled, Bloom.Parent = false, Lighting

	local LightPart = Protected[Instance.new("Part")]
	LightPart.Anchored, LightPart.CanQuery, LightPart.CanCollide, LightPart.CanTouch, LightPart.Transparency = true, false, false, false, 1
	LightPart.Size, LightPart.Parent = Vector3.one * 0.1, workspace

	local Light = Protected[Instance.new("SpotLight")]
	Light.Face, Light.Enabled, Light.Parent = Enum.NormalId.Front, false, LightPart
	self.Bloom, self.LightPart, self.Light = Bloom, LightPart, Light
end

function WorldModule:Update()
	local Bloom, LightPart, Light = self.Bloom, self.LightPart, self.Light
	local LightingSaved, ThirdPersonViewSaved = self.LightingSaved, self.ThirdPersonViewSaved
	if Visuals.Lighting_Custom then
		if not LightingSaved then
			LightingSaved = {}
			for Property in next, LightingProperties do
				LightingSaved[Property] = Lighting[Property]
			end
		end
		for Property, Flag in next, LightingProperties do
			Lighting[Property] = Visuals[Flag]
		end
	elseif LightingSaved then
		for Property, Value in next, LightingSaved do
			Lighting[Property] = Value
		end
		LightingSaved = nil
	end

	Bloom.Enabled = Visuals.Lighting_Bloom
	if Bloom.Enabled then
		Bloom.Intensity, Bloom.Size, Bloom.Threshold = Visuals.Lighting_BloomIntensity, Visuals.Lighting_BloomSize, Visuals.Lighting_BloomThreshold
	end

	Light.Enabled = Visuals.Lighting_Flashlight
	if Light.Enabled then
		LightPart.CFrame = Camera.CFrame
		Light.Color, Light.Brightness = Visuals.Lighting_FlashlightColor, Visuals.Lighting_FlashlightBrightness
		Light.Range, Light.Angle = Visuals.Lighting_FlashlightRange, Visuals.Lighting_FlashlightAngle
	end

	local Current = CombatService.GetCurrentWeapon()
	local Aimable = Current and Current.Controller and Current.Controller.Aimable
	if Visuals.World_ThirdPersonView and not (Aimable and Aimable:IsAiming()) then
		if not ThirdPersonViewSaved then
			ThirdPersonViewSaved = {LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance}
			Settings.SetForceCameraMode(WorldModule, Constant.CameraMode.ThirdPerson, 100)
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
		end
		LocalPlayer.CameraMinZoomDistance = Visuals.World_ThirdPersonViewDistance
		LocalPlayer.CameraMaxZoomDistance = Visuals.World_ThirdPersonViewDistance
	elseif ThirdPersonViewSaved then
		LocalPlayer.CameraMinZoomDistance = ThirdPersonViewSaved[2]
		LocalPlayer.CameraMaxZoomDistance = ThirdPersonViewSaved[3]
		LocalPlayer.CameraMode = ThirdPersonViewSaved[1]
		Settings.SetForceCameraMode(WorldModule, nil)
		ThirdPersonViewSaved = nil
		local ActiveCamera = Camera.CameraType ~= Enum.CameraType.Scriptable and CameraController.GetRbxCameraModule().activeCameraController
		if ActiveCamera then
			ActiveCamera:Enable(false)
			ActiveCamera:Enable(true)
		end
	end

	self.LightingSaved, self.ThirdPersonViewSaved = LightingSaved, ThirdPersonViewSaved
end

function ViewModelModule:AddModel(Model, ArmsOnly, ModelData)
	local Record = {ModelData = ModelData, Parts = {}, Connections = {}, Clothes = {}, Appearance = {}, Surfaces = {}}
	local function Add(Part)
		if ArmsOnly and Part:FindFirstAncestorOfClass("Model") ~= Model then
			return
		end

		Record.ChamKey = nil
		if Part:IsA("BasePart") and Part.Name ~= "AimPoint" and Part.Name ~= "ScopeCross" and Part.Name ~= "ScopeTip" then
			if Part.Transparency >= 1 then
				local Connection
				Connection = Connect(Part:GetPropertyChangedSignal("Transparency"), function()
					if Part.Transparency < 1 then
						Connection:Disconnect()
						Add(Part)
					end
				end, Record.Connections)
				return
			end
			Record.Parts[Part] = {Color = Part.Color, Material = Part.Material, Transparency = Part.Transparency}
			local Saved = {MaterialVariant = Part.MaterialVariant}
			local Override = {MaterialVariant = ""}
			if Part:IsA("MeshPart") then
				Saved.TextureID, Override.TextureID = Part.TextureID, ""
			end
			Record.Appearance[Part] = {Saved = Saved, Override = Override}
		elseif Part:IsA("SpecialMesh") then
			Record.Appearance[Part] = {Saved = {TextureId = Part.TextureId, VertexColor = Part.VertexColor}, Override = {TextureId = "", VertexColor = Vector3.one}}
		elseif Part:IsA("Decal") or Part:IsA("Texture") then
			Record.Appearance[Part] = {Saved = {Transparency = Part.Transparency}, Override = {Transparency = 1}}
		elseif Part:IsA("SurfaceAppearance") then
			Record.Surfaces[Part] = Part.Parent
		elseif Part:IsA("Shirt") then
			Record.Clothes[Part] = Part.ShirtTemplate
		end
	end

	local function AddConnections(Root)
		if not Root or Root:IsDescendantOf(Model) then
			return
		end

		for _,Part in ipairs(Root:QueryDescendants("BasePart, SpecialMesh, Decal, Texture, SurfaceAppearance, Shirt")) do
			Add(Part)
		end

		Connect(Root.DescendantAdded, Add, Record.Connections)
		Connect(Root.DescendantRemoving, function(Part)
			Record.Parts[Part], Record.Clothes[Part] = nil, nil
			Record.Appearance[Part] = nil
		end, Record.Connections)
	end

	AddConnections(Model)
	if ModelData then
		if ModelData.Model ~= Model then
			AddConnections(ModelData.Model)
		end
		AddConnections(ModelData.Rigs and ModelData.Rigs.CustomRigMappedContainer)
		AddConnections(ModelData.Offhand and ModelData.Offhand.Rigs.CustomRigMappedContainer)
		AddConnections(ModelData.OutsideInstancesRoot)
	end

	return Record
end

function ViewModelModule:Cham(Record, Prefix)
	local Enabled = Prefix and Visuals[Prefix]
	if not Enabled and not Record.IsCham then
		return
	end

	local Key = Enabled and (tostring(Visuals[Prefix .. "Color"]) .. Visuals[Prefix .. "Material"] .. tostring(Visuals[Prefix .. "Transparency"]))
	if Record.IsCham == Enabled and Record.ChamKey == Key then
		return
	end

	Record.ChamKey = Key
	for Object, Appearance in next, Record.Appearance do
		if Object.Parent then
			for Property, Value in next, Appearance.Saved do
				if Enabled and not Record.IsCham then
					Value = Object[Property]
					Appearance.Saved[Property] = Value
				end
				Object[Property] = Enabled and Appearance.Override[Property] or Value
			end
		end
	end

	for Surface, Parent in next, Record.Surfaces do
		if Enabled then
			Surface.Parent = nil
		elseif Parent.Parent then
			Surface.Parent = Parent
		end
	end

	local Color = Enabled and Visuals[Prefix .. "Color"]
	local Material = Enabled and Enum.Material[Visuals[Prefix .. "Material"]]
	local Transparency = Enabled and Visuals[Prefix .. "Transparency"]
	for Part, Saved in next, Record.Parts do
		if Part.Parent then
			if Enabled and not Record.IsCham then
				Saved.Color, Saved.Material, Saved.Transparency = Part.Color, Part.Material, Part.Transparency
			end
			Part.Color = Color or Saved.Color
			Part.Material = Material or Saved.Material
			Part.Transparency = Transparency or Saved.Transparency
		end
	end

	for Shirt, Template in next, Record.Clothes do
		if Shirt.Parent then
			if Enabled and not Record.IsCham then
				Template = Shirt.ShirtTemplate
				Record.Clothes[Shirt] = Template
			end
			Shirt.ShirtTemplate = Enabled and "" or Template
		end
	end
	Record.IsCham = Enabled
end

function ViewModelModule:Release(Record)
	if Record then
		self:Cham(Record)
		for _,Connection in ipairs(Record.Connections) do
			Connection:Disconnect()
		end
	end
end

function ViewModelModule:Update()
	local Current = CombatService.GetCurrentWeapon()
	local Aimable = Current and Current.Controller and Current.Controller.Aimable
	local Controller = Current and Current.Controller
	local Record = Controller and Controller:GetModel(Constant.ModelType.FirstPerson, true)
	local Model = Record and Record.Model
	local WeaponModel, WeaponController, WeaponRecord = self.WeaponModel, self.WeaponController, self.WeaponRecord
	local GloveModel, GloveController, GloveRecord = self.GloveModel, self.GloveController, self.GloveRecord
	local TrackedArmModel, ArmRecord = self.TrackedArmModel, self.ArmRecord
	self.WeaponModel = Model
	self.WeaponAiming = Aimable and Aimable:IsAiming() or false

	if Model ~= WeaponModel or Controller ~= WeaponController or not Visuals.ViewModel_WeaponChams then
		self:Release(WeaponRecord)
		WeaponModel, WeaponController, WeaponRecord = Model, Controller, nil
	end

	if Visuals.ViewModel_WeaponChams and Model and not WeaponRecord then
		WeaponRecord = self:AddModel(Model, nil, Record)
	end

	if WeaponRecord then
		self:Cham(WeaponRecord, "ViewModel_WeaponChams")
	end

	local Glove, GloveView, GloveData, GloveRoot
	if Visuals.ViewModel_GloveChams then
		Glove = CombatService.GetWeapon(Constant.EquipmentSlot.Glove)
		GloveView = Glove and Glove.Controller
		GloveData = GloveView and GloveView:GetModel(Constant.ModelType.FirstPerson, true)
		local GloveAccessory = GloveView and GloveView:GetAccessory(Constant.ModelType.FirstPerson, true)
		GloveRoot = GloveAccessory and GloveAccessory.Model or GloveData and GloveData.Model
	end
	if GloveRoot ~= GloveModel or GloveView ~= GloveController or GloveRecord and GloveRecord.ModelData ~= GloveData or not Visuals.ViewModel_GloveChams then
		self:Release(GloveRecord)
		GloveModel, GloveController, GloveRecord = GloveRoot, GloveView, nil
	end

	if Visuals.ViewModel_GloveChams and GloveRoot and not GloveRecord then
		GloveRecord = self:AddModel(GloveRoot, nil, GloveData)
	end

	if GloveRecord then
		self:Cham(GloveRecord, "ViewModel_GloveChams")
	end

	if self.ArmModel ~= TrackedArmModel or not Visuals.ViewModel_ArmChams then
		self:Release(ArmRecord)
		TrackedArmModel, ArmRecord = self.ArmModel, nil
	end

	if Visuals.ViewModel_ArmChams and TrackedArmModel and not ArmRecord then
		ArmRecord = self:AddModel(TrackedArmModel, true)
	end

	if ArmRecord then
		self:Cham(ArmRecord, "ViewModel_ArmChams")
	end

	self.WeaponModel, self.WeaponController, self.WeaponRecord = WeaponModel, WeaponController, WeaponRecord
	self.GloveModel, self.GloveController, self.GloveRecord = GloveModel, GloveController, GloveRecord
	self.TrackedArmModel, self.ArmRecord = TrackedArmModel, ArmRecord
end

function ViewModelModule:Init()
	ns__hooktablefunction(Modules.FakeArm, "OnRender", function(Original, self, ...)
		if self.Instance == LocalPlayer then
			ViewModelModule.ArmModel = self.Model
		end

		Original(self, ...)

		local Model = self.Instance == LocalPlayer and ViewModelModule.WeaponModel
		if Model and Visuals.ViewModel_WeaponSpin and not ViewModelModule.WeaponAiming then
			Model:PivotTo(Model:GetPivot() * CFrame.Angles(0, -math.rad(os.clock() * Visuals.ViewModel_SpinSpeed), 0))
		end
	end)

	ns__hooktablefunction(Modules.Bobbing, "Render", function(Original, self, DeltaTime, Frame, Offset)
		if self.Entity.Instance == LocalPlayer then
			local ResultFrame, ResultOffset = Frame, Offset
			if not Miscellaneous.WeaponMods_NoWalkSway then
				ResultFrame, ResultOffset = Original(self, DeltaTime, Frame, Offset)
			end

			if not (Visuals.ViewModel_CustomOffset or Visuals.ViewModel_CustomPitch or Visuals.ViewModel_CustomYaw or Visuals.ViewModel_CustomRoll) then
				return ResultFrame, ResultOffset
			end

			local Weapon = CombatService.GetCurrentWeapon()
			local Aimable = Weapon and Weapon.Controller and Weapon.Controller.Aimable
			if Aimable and Aimable:IsAiming() then
				return ResultFrame, ResultOffset
			end

			return ResultFrame, ResultOffset * CFrame.new(Visuals.ViewModel_CustomOffset and Vector3.new(
				Visuals.ViewModel_OffsetX, Visuals.ViewModel_OffsetY, Visuals.ViewModel_OffsetZ
			) or Vector3.zero) * CFrame.Angles(math.rad(
				Visuals.ViewModel_CustomPitch and Visuals.ViewModel_Pitch or 0
			), math.rad(Visuals.ViewModel_CustomYaw and Visuals.ViewModel_Yaw or 0), math.rad(
				Visuals.ViewModel_CustomRoll and Visuals.ViewModel_Roll or 0
			))
		end
		return Original(self, DeltaTime, Frame, Offset)
	end)
end

function WeaponModsModule:Update()
	if not Miscellaneous.WeaponMods_CustomMuzzleFlash then
		for Child, Saved in next, self.Muzzles do
			if Child.Parent then
				Child.Color = Saved.Color
				if Saved.Size then
					Child.Size = Saved.Size
				else
					Child.Brightness = Saved.Brightness
					Child:SetAttribute("Brightness", Saved.BrightnessAttribute)
				end
			end
			self.Muzzles[Child] = nil
		end
	end
end

function WeaponModsModule:Init()
	local Muzzles = self.Muzzles
	ns__hooktablefunction(Modules.Sway, "Render", function(Original, self, DeltaTime, Frame, Offset)
		if self.Entity == LocalEntity and Miscellaneous.WeaponMods_NoWeaponSway then
			return Frame, Offset
		end
		return Original(self, DeltaTime, Frame, Offset)
	end)

	ns__hooktablefunction(VisualComponents.Aimable, "OnAim", function(Original, self, Time, Args, ...)
		if self.Instance == LocalEntity.Instance and Miscellaneous.WeaponMods_InstantAim and Args then
			Args.AimTime, Args.DelayTime = 0, 0
		end
		return Original(self, Time, Args, ...)
	end)

	ns__hooktablefunction(Modules.ArmAim, "SetArmAim", function(Original, self, Part, Duration, Delay)
		if self.Entity == LocalEntity and Miscellaneous.WeaponMods_InstantAim then
			Duration, Delay = 0, 0
		end
		return Original(self, Part, Duration, Delay)
	end)

	ns__hooktablefunction(VisualComponents.Shootable, "EmitFire", function(Original, self, Args)
		if self.Instance == LocalEntity.Instance and Miscellaneous.WeaponMods_CustomMuzzleFlash and self.Muzzle then
			local Muzzle = self.Muzzle:GetMuzzle(Args)
			if Muzzle then
				for _,Child in ipairs(Muzzle:QueryDescendants(">ParticleEmitter, >Light")) do
					local Saved = Muzzles[Child]
					if not Saved then
						Saved = {Color = Child.Color, Size = Child:IsA("ParticleEmitter") and Child.Size, Brightness = Child:IsA("Light") and Child.Brightness, BrightnessAttribute = Child:IsA("Light") and Child:GetAttribute("Brightness")}
						Muzzles[Child] = Saved
					end
					Child.Color = Saved.Size and ColorSequence.new(Miscellaneous.WeaponMods_MuzzleFlashColor) or Miscellaneous.WeaponMods_MuzzleFlashColor
					if Saved.Size then
						local Points = {}
						for _,Point in ipairs(Saved.Size.Keypoints) do
							table.insert(Points, NumberSequenceKeypoint.new(Point.Time, Point.Value * Miscellaneous.WeaponMods_MuzzleFlashSize, Point.Envelope * Miscellaneous.WeaponMods_MuzzleFlashSize))
						end
						Child.Size = NumberSequence.new(Points)
					else
						Child.Brightness = Saved.Brightness
						Child:SetAttribute("Brightness", Miscellaneous.WeaponMods_MuzzleFlashSize == 0 and 0 or Saved.BrightnessAttribute)
					end
				end
			end
		end
		return Original(self, Args)
	end)
end

function TriggerBotModule:GetAttackComponent()
	if not IsPlaying() or not LocalEntity:CanAttack() then
		return
	end

	local Weapon = CombatService.GetCurrentWeapon()
	local Component = Weapon and Weapon._Shootable
	if Component and not self.PrimaryActions[Weapon] then
		self.PrimaryActions[Weapon] = true
		ns__hooktablefunction(Weapon, "OnPrimaryAction", function(Original, _self, Input)
			if Aiming.RageBot_Enabled and Aiming.RageBot_BlockShooting and IsPlaying() and not Input.End then
				return true
			end
			return Original(_self, Input)
		end)
	end

	if Component and Weapon.Activated and Component.LocalShoot then
		return Component
	end
end

function TriggerBotModule:Fire()
	if self.FiringThread and coroutine.status(self.FiringThread) ~= "dead" then
		return
	end

	local Component = self:GetAttackComponent()
	if self.OwnedComponent and self.OwnedComponent ~= Component then
		self.OwnedComponent:StopShootingTimer({Input = self.Input})
		self.OwnedComponent = nil
	end

	if not Component then
		return
	end

	if Component:IsFullAuto() then
		self.OwnedComponent = Component
		return Component:StartShootingTimer({Input = self.Input})
	end

	if not Component:CanShootNow() then
		return
	end

	self.FiringThread = coroutine.create(function()
		Component:LocalShoot()
		self.FiringThread = nil
	end)
	task.spawn(self.FiringThread)
end

function TriggerBotModule:Stop()
	local OwnedComponent = self.OwnedComponent
	if OwnedComponent then
		OwnedComponent:StopShootingTimer({Input = self.Input})
		self.OwnedComponent = nil
	end
end

function TriggerBotModule:Update()
	local TriggerTarget, Parts = nil, Aiming.Aimbot_TriggerBotParts
	if Aiming.Aimbot_TriggerBot and Parts and (Parts.Head or Parts.Torso or Parts.Arms or Parts.Legs) and IsPlaying() and LocalEntity:IsAlive() then
		local Origin = Camera.CFrame.Position
		local Hit = workspace:Raycast(Origin, Camera.CFrame.LookVector * (GameConfig.Combat.BulletMaxDistance or 1000), VisibilityModule.Params)
		local Entity = Hit and EntityService.FetchEntity(Hit.Instance)
		local Entry = Entity and PlayersModule.EntityCache[Entity]
		if Entry and VisibilityModule:IsValid(Entry, Aiming.Aimbot_ForceFieldCheck) then
			local Group = Entry.PartGroup[Hit.Instance]
			if Group and Parts[Group] or not Group and Parts.Head and Parts.Torso and Parts.Arms and Parts.Legs then
				local Now = os.clock()
				if self.Entry ~= Entry then
					self.Entry, self.EntryChangedAt = Entry, Now
				end

				local ReactionDelay = Aiming.Aimbot_TriggerBotReactionDelay * 0.001
				TriggerTarget = {
					Entry = Entry,
					Part = Hit.Instance,
					Position = Hit.Position,
					Visible = true,
					Origin = Origin,
					Ready = ReactionDelay <= 0 or Now - self.EntryChangedAt >= ReactionDelay
				}
			end
		end
	end

	if not TriggerTarget then
		self.Entry, self.EntryChangedAt = nil, nil
	end

	self.Target = TriggerTarget
	local Target = TriggerTarget or (Aiming.RageBot_Enabled and PlayersModule.RageTarget)
	if not Target or not Target.Visible or Target.Ready == false then
		self.PendingEntry, self.ShotPending = nil, false
		return self:Stop()
	end

	local ShotDelay = Aiming.Aimbot_TriggerBotShotDelay * 0.001
	if TriggerTarget and ShotDelay > 0 then
		local Entry = TriggerTarget.Entry
		if self.PendingEntry ~= Entry then
			self.PendingEntry, self.ShotPending = Entry, true
			task.delay(ShotDelay, function()
				if self.PendingEntry == Entry and self.ShotPending then
					self.ShotPending = false
					local Current = self.Target
					if Current and Current.Entry == Entry and Current.Ready then
						self:Fire()
					end
				end
			end)
		end

		if self.ShotPending then
			return self:Stop()
		end
	else
		self.PendingEntry, self.ShotPending = nil, false
	end
	self:Fire()
end

local FOVCircleDots = table.create(48)
for Index = 1, 48 do
	FOVCircleDots[Index] = Vector2.new(math.cos(Index / 48 * TwoPi), math.sin(Index / 48 * TwoPi))
end

function AimbotModule:Update(DeltaTime)
	local Target = PlayersModule.Target
	if Aiming.Aimbot_Type == "Camera" and Target and Target.Visible then
		Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, Target.Position), Aiming.Aimbot_Smoothness <= 1 and 1 or 1 - math.exp(-60 * DeltaTime / Aiming.Aimbot_Smoothness))
	end

	if not (Aiming.Aimbot_Enabled and Aiming.Aimbot_Type ~= "None" and IsPlaying()) or not (Aiming.Aimbot_FOVCircle or Aiming.Aimbot_TargetTracer) then
		return
	end

	local Center = ScreenCenter
	local Screen, OnScreen
	if Target then
		Screen, OnScreen = Camera:WorldToViewportPoint(Target.Position)
	end

	if Aiming.Aimbot_TargetTracer and OnScreen then
		ImDrawing.Line(Center, Vector2.new(Screen.X, Screen.Y), Aiming.Aimbot_TargetTracerColor, 1, Aiming.Aimbot_TargetTracerOpacity)
	end

	if not Aiming.Aimbot_FOVCircle then
		return
	end

	if Aiming.Aimbot_FOVCircleFollowTarget and OnScreen then
		Center = Vector2.new(Screen.X, Screen.Y)
	end

	local Radius = Aiming.Aimbot_FOVCircleRadius
	if Aiming.Aimbot_FOVCircleFireExpansion then
		Radius += Aiming.Aimbot_FOVCircleFireAmount * 2 * math.clamp(1 - (os.clock() - PlayersModule.LastShot) / Aiming.Aimbot_FOVCircleFireDuration, 0, 1)
	end

	if Aiming.Aimbot_FOVCircleDotted and not Aiming.Aimbot_FOVCircleFilled then
		for _,Offset in ipairs(FOVCircleDots) do
			ImDrawing.Circle(true, Center + Offset * Radius, Aiming.Aimbot_FOVCircleThickness, Aiming.Aimbot_FOVCircleColor, 1, Aiming.Aimbot_FOVCircleOpacity)
		end
	else
		ImDrawing.Circle(Aiming.Aimbot_FOVCircleFilled, Center, Radius, Aiming.Aimbot_FOVCircleColor, Aiming.Aimbot_FOVCircleThickness, Aiming.Aimbot_FOVCircleOpacity)
	end
end

local CustomSounds = {
	["Osu"] = "rbxassetid://7172607676", ["MLG"] = "rbxassetid://109817519733426",
	["Bonk"] = "rbxassetid://5682262154", ["Rust"] = "rbxassetid://5043539486",
	["Metal"] = "rbxassetid://8917041751", ["Skeet"] = "rbxassetid://83717596220569", ["Quack"] = "rbxassetid://6435400690",
	["Katana"] = "rbxassetid://7122613461", ["Neverlose"] = "rbxassetid://18391691942", ["Undertale"] = "rbxassetid://1471213022",
	["Jet Set Radio"] = "rbxassetid://97113622160405", ["TF2 Critical"] = "rbxassetid://8255306220",
	["TF2 Frying Pan"] = "rbxassetid://18922477538", ["TF2 Alternative"] = "rbxassetid://2868331684"
}
local SoundTypes = {
	Shoot = "SoundOverride_Shoot", ShootCharged = "SoundOverride_Shoot",
	Hit = "SoundOverride_Hit", HeavyHit = "SoundOverride_Hit", CritHit = "SoundOverride_Hit",
	MeleeHit = "SoundOverride_Hit", MeleeCritHit = "SoundOverride_Hit"
}

function SoundModule:Play(Flag)
	local Sound = Protected[Instance.new("Sound")]
	Sound.SoundId = CustomSounds[Miscellaneous[Flag .. "Sound"]]
	Sound.Volume = Miscellaneous[Flag .. "Volume"]
	Sound.PlayOnRemove = true
	Sound.Parent = CoreGui
	Sound:Destroy()
	return Sound
end

function SoundModule:Hook(Controller)
	if Controller.Instance ~= LocalPlayer or self.Hooked[Controller] then
		return
	end

	self.Hooked[Controller] = true
	ns__hooktablefunction(Controller, "PlaySoundOn", function(Original, self, Name, Parent, Options)
		local Flag = SoundTypes[Name]
		if Flag and Miscellaneous[Flag] then
			if Name ~= "CritHit" and self:CanPlaySound() then
				return SoundModule:Play(Flag)
			end
			return
		end
		return Original(self, Name, Parent, Options)
	end)

	if Controller.Weapons then
		for _,Child in next, Controller.Weapons do
			self:Hook(Child)
		end
	end
end

function SoundModule:Init()
	Modules.Weapon.Event.Created:Connect(function(Controller)
		SoundModule:Hook(Controller)
	end)
	for _,Weapon in next, CombatService.GetWeapons() or {} do
		if Weapon.Controller then
			SoundModule:Hook(Weapon.Controller)
		end
	end
end

local CommonMelee = CombatComponents.Meleeable._common

function KnifeAuraModule:FindTargets(Frame)
	local Hits, Nearest, Distance = {}, nil, math.huge
	local Selection = Miscellaneous.KnifeAura_Part
	VisibilityModule:Update()
	for _,Entry in ipairs(PlayersModule.Players) do
		if not VisibilityModule:IsValid(Entry, true) then
			continue
		end

		for _,Part in ipairs(Entry.Parts) do
			if Selection ~= "Best" and Part ~= (Selection == "Torso" and Entry.Body or Entry.Head) then
				continue
			end

			if not Part:IsDescendantOf(Entry.Model) then
				continue
			end

			local Position = Part.Position
			local DistanceToPart = (Position - Frame.Position).Magnitude
			if DistanceToPart > Miscellaneous.KnifeAura_Range or not Miscellaneous.KnifeAura_Wallbang and not VisibilityModule:CanHit(Entry, Position, Frame.Position) then
				continue
			end

			local Offset = Frame:PointToObjectSpace(Position)
			if DistanceToPart < Distance then
				Nearest, Distance = Position, DistanceToPart
			end

			Hits[#Hits + 1] = {Instance = Entry.Entity.Instance, Headshot = Part.Name == "Head", Distance = DistanceToPart, HAngle = math.atan2(Offset.X, -Offset.Z)}
			break
		end
	end
	return Hits, Nearest
end

function KnifeAuraModule:Update()
	local Weapon = Miscellaneous.KnifeAura_Enabled and CombatService.GetCurrentWeapon()
	local Component = Weapon and Weapon.Activated and not Weapon._Shootable and Weapon._Meleeable
	if not Component or not IsPlaying() or not LocalEntity:IsAlive() or not LocalEntity:CanAttack() or not LocalRoot then
		Component = nil
	end

	self.Yaw = nil
	if Component then
		local Hits, Position = self:FindTargets(LocalRoot.CFrame)
		if #Hits == 0 then
			Component = nil
		elseif Miscellaneous.KnifeAura_LookAtTarget then
			local Delta = Position - LocalRoot.Position
			if Delta.X ~= 0 or Delta.Z ~= 0 then
				self.Yaw = math.atan2(-Delta.X, -Delta.Z)
			end
		end
	end

	if self.Owned and self.Owned ~= Component then
		if not self.Owned.Destroyed and self.Owned.Holder then
			self.Owned:StopMeleeTimer({Input = self.Input})
		end
		self.Owned = nil
	end

	if not Component then
		return
	end

	local Module = self
	if not self.Handlers[Component] then
		self.Handlers[Component] = true
		for _,Name in ipairs({"_SimpleMeleeHandler", "_MeleeHandler"}) do
			ns__hooktablefunction(Component, Name, function(Original, self, ...)
				if self ~= Module.Owned or not Miscellaneous.KnifeAura_Enabled then
					return Original(self, ...)
				end

				local State,_,Segment = ...
				local Deadline = os.clock() + (Segment.Stop - Segment.Start) / self:GetCurrentAttackRate(CommonMelee.Action.Melee)
				local Seen = {}
				while self == Module.Owned and Miscellaneous.KnifeAura_Enabled and IsPlaying() and LocalEntity:IsAlive() and self._Meleeing == State and not State.Failed and os.clock() <= Deadline do
					if not LocalRoot then
						break
					end

					local Hits = Module:FindTargets(LocalRoot.CFrame)
					for Index = #Hits, 1, -1 do
						local Target = Hits[Index].Instance
						if Seen[Target] then
							table.remove(Hits, Index)
						else
							Seen[Target] = true
						end
					end

					if #Hits > 0 then
						local Origin, DetectAt = CameraController.GetSafeCombatOrigin(false)
						self:FireAction(CommonMelee.Action.MeleeHit, {Origin = LocalRoot.CFrame, CombatOrigin = Origin, DetectAt = DetectAt or Origin.Position, Targets = Hits, Seg = Segment.Num, Hitlag = false, ReplicateTime = ReplicateService.GetReplicateTime()})
					end

					RunService.PreSimulation:Wait()
				end
			end)
		end
	end
	self.Owned = Component
	Component:StartMeleeTimer({Input = self.Input})
end

function MovementModule:Init()
	local function ResetMovementModule()
		if self.Active then
			self.Epoch += 1
			self.NextSend, self.Pending = 0, false

			local Humanoid = self.Humanoid
			if Humanoid and Humanoid.Parent then
				Humanoid.AutoRotate = self.AutoRotate
			end

			local Controller = self.Controller
			if Controller then
				Controller:SetLocalLookPaused(self.Key, false)
				Controller.TrackPitchAndYaw = self.TrackPitchAndYaw
				Controller:SetCustomPitchYaw()
			end

			self.Humanoid, self.Controller, self.Active = nil, nil, false
			self.TrackPitchAndYaw, self.DesiredPitch, self.DesiredYaw = nil, nil, nil
		end
		self.ObservedRoot = nil
	end

	LocalPlayer.CharacterRemoving:Connect(ResetMovementModule)
	LocalEntity.LocalEvent.Teleporting:Connect(ResetMovementModule)
	EntityService.Entity.LocalEvent.Teleported:Connect(ResetMovementModule)
	EntityService.Entity.LocalEvent.Spawned:Connect(ResetMovementModule)
	EntityService.Entity.LocalEvent.Died:Connect(ResetMovementModule)

	local Invoke = Modules.NetworkHelper.Packets.EntityService.Packets.queries.PitchYaw.invoke
	RunService.PreSimulation:Connect(function(DeltaTime)
		local CurrentHumanoid, Root = LocalHumanoid, LocalRoot
		local CurrentController = LocalEntity.Controller
		local Enabled = Miscellaneous.Movement_AntiAim
		local AuraYaw = KnifeAuraModule.Yaw
		local Rotate = AuraYaw or Enabled and (Miscellaneous.Movement_AntiAim_Yaw or Miscellaneous.Movement_AntiAim_Jitter or Miscellaneous.Movement_AntiAim_Spin)
		local Aim = Rotate or Enabled and Miscellaneous.Movement_AntiAim_Pitch
		if not Aim or not IsPlaying() or not LocalEntity:IsAlive() or not Root or not CurrentHumanoid or CurrentHumanoid.Health <= 0 then
			ResetMovementModule()
		elseif Root ~= MovementModule.ObservedRoot then
			ResetMovementModule()
			MovementModule.ObservedRoot = Root
		else
			if MovementModule.Humanoid ~= CurrentHumanoid or MovementModule.Controller ~= CurrentController then
				ResetMovementModule()
				MovementModule.ObservedRoot = Root
				MovementModule.Humanoid, MovementModule.AutoRotate, MovementModule.Controller = CurrentHumanoid, CurrentHumanoid.AutoRotate, CurrentController
				if MovementModule.Controller then
					MovementModule.TrackPitchAndYaw = ns__hooktablefunction(MovementModule.Controller, "TrackPitchAndYaw", function(Original, self, ...)
						if MovementModule.Active and Miscellaneous.Movement_AntiAim and Miscellaneous.Movement_AntiAim_Pitch and MovementModule.DesiredPitch then
							self:SetCustomPitchYaw(MovementModule.DesiredPitch, MovementModule.DesiredYaw)
						end
						return Original(self, ...)
					end)
				end
			end

			local Now = os.clock()
			if not MovementModule.Active then
				MovementModule.Started, MovementModule.Active = Now, true
			end

			MovementModule.Humanoid.AutoRotate = not Rotate and MovementModule.AutoRotate

			if MovementModule.Controller then
				MovementModule.Controller:SetLocalLookPaused(MovementModule.Key, Rotate)
			end

			local Pitch, Yaw = Camera.CFrame:ToOrientation()
			if Enabled then
				if Miscellaneous.Movement_AntiAim_Yaw then
					local Mode = Miscellaneous.Movement_AntiAim_YawMode
					if Mode == "Custom - Relative" then
						Yaw += math.rad(Miscellaneous.Movement_AntiAim_YawAmount)
					elseif Mode == "Custom - Absolute" then
						Yaw = math.rad(Miscellaneous.Movement_AntiAim_YawAmount)
					elseif Mode == "Backwards" then
						Yaw += math.pi
					elseif Mode == "Random" then
						Yaw = math.random() * TwoPi - math.pi
					end
				end

				if Miscellaneous.Movement_AntiAim_Pitch then
					local Mode = Miscellaneous.Movement_AntiAim_PitchMode
					if Mode == "Custom - Relative" then
						Pitch += math.rad(Miscellaneous.Movement_AntiAim_PitchAmount)
					elseif Mode == "Custom - Absolute" then
						Pitch = math.rad(Miscellaneous.Movement_AntiAim_PitchAmount)
					elseif Mode == "Rotate" then
						Pitch = math.sin(Now * Miscellaneous.Movement_AntiAim_PitchSpeed * 0.5) * HalfPi
					elseif Mode == "Random" then
						Pitch = (math.random() - 0.5) * math.pi
					end
				end

				if Miscellaneous.Movement_AntiAim_Jitter then
					Yaw += (math.random() * 2 - 1) * math.rad(Miscellaneous.Movement_AntiAim_JitterAmount) * 0.25
				end

				if Miscellaneous.Movement_AntiAim_Spin then
					Yaw += (Now - MovementModule.Started) * math.rad(Miscellaneous.Movement_AntiAim_SpinSpeed) * (Miscellaneous.Movement_AntiAim_SpinDirection == "Left" and 1 or -1)
				end
			end

			Yaw = AuraYaw or Yaw
			Pitch = math.clamp(Pitch, -HalfPi2, HalfPi2)
			Yaw = (Yaw + math.pi) % TwoPi - math.pi
			MovementModule.DesiredPitch, MovementModule.DesiredYaw = Pitch, Yaw

			if Rotate then
				Root.CFrame = CFrame.new(Root.Position) * CFrame.fromOrientation(0, Yaw, 0)
			end

			if Aim and not MovementModule.Pending and Now >= MovementModule.NextSend then
				MovementModule.Pending, MovementModule.NextSend = true, Now + 0.1
				local SendEpoch = MovementModule.Epoch
				task.spawn(function()
					if SendEpoch == MovementModule.Epoch and MovementModule.Active then
						Invoke({Time = workspace:GetServerTimeNow(), Pitch = Pitch, Yaw = Yaw})
					end

					if SendEpoch == MovementModule.Epoch then
						MovementModule.Pending = false
					end
				end)
			end
		end

		if TeleportGuard.Active and Miscellaneous.Movement_Speed and Root and CurrentHumanoid and CurrentHumanoid.Health > 0 then
			Root.CFrame += CurrentHumanoid.MoveDirection * Miscellaneous.Movement_SpeedAmount * DeltaTime
		end
	end)
end

function TeleportGuard:Init()
	local Hook = hookmetamethod or hook_meta_method
	if Hook then
		local Original
		Original = Hook(game, "__namecall", (newcclosure or new_c_closure or function(Closure) return Closure end)(function(self, ...)
			if typeof(self) == "Instance" and self.Name == "ClientTeleported" then
				return
			end
			return Original(self, ...)
		end))
		self.Active = true
	else
		local ClientTeleported = game:QueryDescendants("#ClientTeleported")[1]
		if ClientTeleported then
			ClientTeleported:Destroy()
			self.Active, hookmetamethod, Shared.hookmetamethod = true, true, true
		end
	end
end

function CombatModule:Init()
	local CommonShootable = CombatComponents.Shootable._common
	local AimQuery = Modules.NetworkHelper.Packets.EntityService.Packets.queries.PitchYaw
	local ShotRequests = setmetatable({}, {__mode = "k"})
	local ShotAim, AlignedEntry, LastAimEntry
	local OriginalAim = ns__hooktablefunction(AimQuery, "invoke", function(Original, Data)
		local Enabled = IsPlaying() and not TriggerBotModule.Target and (Aiming.RageBot_Enabled or Aiming.Aimbot_Enabled and Aiming.Aimbot_Type == "Silent")
		local Target = Enabled and (Aiming.RageBot_Enabled and PlayersModule.RageTarget or not Aiming.RageBot_Enabled and Aiming.Aimbot_HitChance == 100 and PlayersModule.Target)
		local Aim = Enabled and ShotAim
		if not Aim and Target and Target.Visible then
			local Delta = Target.Position - Target.Origin
			if Delta.Magnitude > 0 then
				local Pitch, Yaw = CFrame.lookAt(Vector3.zero, Delta):ToOrientation()
				Aim = {Pitch = Pitch, Yaw = Yaw, Entry = Target.Entry}
			end
		end

		if Aim then
			Data.Pitch, Data.Yaw = Aim.Pitch, Aim.Yaw
		end

		local Entry = Aim and Aim.Entry
		if Entry ~= LastAimEntry then
			AlignedEntry = nil
		end

		LastAimEntry = Entry
		local Result = Original(Data)
		if Entry and Entry == LastAimEntry and Result then
			AlignedEntry = Entry
		end

		return Result
	end)

	ns__hooktablefunction(CommonShootable, "Shoot", function(Original, Component, Origin, Direction, Args)
		if not IsPlaying() or Component:GetHolderEntity() ~= LocalEntity then
			return Original(Component, Origin, Direction, Args)
		end

		local Thread, Timer = coroutine.running(), Component._ShootingTask
		local Automated = Thread == TriggerBotModule.FiringThread or Timer and Timer.Task == Thread and Timer.Inputs[TriggerBotModule.Input]
		if Aiming.RageBot_Enabled and Aiming.RageBot_BlockShooting and not Automated then
			return
		end

		local Shot
		if not TriggerBotModule.Target and (Aiming.RageBot_Enabled or Aiming.Aimbot_Enabled and Aiming.Aimbot_Type == "Silent") then
			VisibilityModule:Update()
			local Frame, DetectAt = CameraController.GetSafeCombatOrigin(false)
			Shot = PlayersModule:GetTarget(Aiming.RageBot_Enabled, Frame.Position)
			if Shot then
				Shot.DetectAt = DetectAt
			end

			if Shot and not Shot.Visible then
				Shot = nil
			end

			if Automated and not Shot then
				return
			end

			if not Aiming.RageBot_Enabled and math.random(1, 100) > Aiming.Aimbot_HitChance then
				Shot = nil
			end
		end

		if not Shot then
			return Original(Component, Origin, Direction, Args)
		end

		if AlignedEntry ~= Shot.Entry then
			local Pitch, Yaw = CFrame.lookAt(Shot.Origin, Shot.Position):ToOrientation()
			local Aim = {Pitch = Pitch, Yaw = Yaw, Entry = Shot.Entry}
			ShotAim = Aim
			AimQuery.invoke({Time = workspace:GetServerTimeNow(), Pitch = Pitch, Yaw = Yaw})
			if ShotAim == Aim then
				ShotAim = nil
			end

			if not IsPlaying() or Component.Destroyed or not Component.Holder or Component:GetHolderEntity() ~= LocalEntity then
				AlignedEntry = nil
				return
			end

			VisibilityModule:Update()
			local Frame, DetectAt = CameraController.GetSafeCombatOrigin(false)
			local Current = PlayersModule:GetTarget(Aiming.RageBot_Enabled, Frame.Position)
			if not Current or not Current.Visible or Current.Entry ~= Shot.Entry then
				AlignedEntry = nil
				return
			end
			Shot = Current
			Shot.DetectAt = DetectAt
		end

		Origin = Shot.Origin
		local Delta = Shot.Position - Origin
		if Delta.Magnitude == 0 then
			return
		end

		Shot.Direction = Delta.Unit
		local Hit = workspace:Raycast(Origin, Shot.Direction * (Delta.Magnitude + 0.1), VisibilityModule.Params)
		local HitTarget = Hit and EntityService.FetchEntity(Hit.Instance) == Shot.Entry.Entity
		Args.Target = Shot.Entry.Entity.Instance
		Args.TargetPos = Shot.Entry.Entity:GetPivot(true):PointToObjectSpace(HitTarget and Hit.Position or Shot.Position)
		Args.TargetHeadshot = HitTarget and Hit.Instance.Name == "Head" or false
		ShotRequests[Args] = Shot

		local Result = Original(Component, Origin, Shot.Direction, Args)
		if not Result then
			ShotRequests[Args] = nil
		end

		return Result
	end)

	ns__hooktablefunction(CombatService, "InvokeAction", function(Original, Weapon, Action, Args)
		local Shot = Action == CommonShootable.Action.Shoot and ShotRequests[Args]
		if not Shot then
			return Original(Weapon, Action, Args)
		end

		ShotRequests[Args] = nil
		if not IsPlaying() then
			return
		end

		local Pitch, Yaw = CFrame.lookAt(Vector3.zero, Shot.Direction):ToOrientation()
		local Aim = {Pitch = Pitch, Yaw = Yaw, Entry = Shot.Entry}
		ShotAim = Aim
		task.spawn(OriginalAim, {Time = workspace:GetServerTimeNow(), Pitch = Pitch, Yaw = Yaw})
		Args.Start, Args.Direction, Args.Spread, Args.DetectAt = Shot.Origin, Shot.Direction, 0, Shot.DetectAt

		if Aiming.RageBot_Enabled and Aiming.RageBot_SpoofScope then
			local Aimable = Weapon:GetComponent(CombatComponents.Aimable)
			if Aimable and not Aimable:IsLocalAiming() then
				local Input = {}
				Aimable:LocalAim(Input, {Holding = true})
				task.defer(function()
					if not Aimable.Destroyed and Aimable.Holder then
						Aimable:LocalAim(Input, false)
					end
				end)
			end
		end

		if ShotAim == Aim then
			ShotAim = nil
		end

		return Original(Weapon, Action, Args)
	end)

	CombatComponents.Shootable.Event.Shooted:Connect(function(_, Component)
		if Component:GetHolderEntity() == LocalEntity then
			PlayersModule.LastShot = os.clock()
		end
	end)
end

PlayersModule:Init()
VisibilityModule:CacheMultiPoint()
CombatModule:Init()
SoundModule:Init()

task.spawn(function()
	TeleportGuard:Init()
	WorldModule:Init()
	FXModule:Init()
	ViewModelModule:Init()
	WeaponModsModule:Init()
	MovementModule:Init()

	Library:BuildUI({Aiming, Visuals, Miscellaneous}, {function()
		VisibilityModule:CacheMultiPoint()
	end, function(Flag)
		SoundModule:Play(Flag)
	end}, (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()))

	task.spawn(function()
		while true do
			local Text = table.remove(FXModule.NotifyQueue, 1)
			while Text do
				Library:Notify(Text, 3)
				Text = table.remove(FXModule.NotifyQueue, 1)
			end

			for _,Entry in ipairs(PlayersModule.Players) do
				local Model = Entry.HighlightModel or Entry.Model
				local Highlight = Highlights[Entry]
				if not Highlight or Entry.HighlightAppliedModel ~= Model then
					if Highlight then
						Highlight:Destroy()
					end
					Highlight = Protected[Instance.new("Highlight")]
					Highlight.Adornee = Model
					Highlight.Parent = CoreGui
					Highlights[Entry] = Highlight
					Entry.HighlightAppliedModel = Model
				end

				local Color = Entry.HighlightColor or Visuals.ESPVisuals_HighlightChamColor
				Highlight.Enabled = Entry.HighlightEnabled == true
				Highlight.FillColor, Highlight.OutlineColor = Color, Color
				Highlight.FillTransparency = Visuals.ESPVisuals_HighlightChamRendering.Fill and Visuals.ESPVisuals_HighlightChamTransparency or 1
				Highlight.OutlineTransparency = Visuals.ESPVisuals_HighlightChamRendering.Outline and Visuals.ESPVisuals_HighlightChamTransparency or 1
				Highlight.DepthMode = Visuals.ESPVisuals_HighlightChamOccluded and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
			end

			for Entry, Highlight in next, Highlights do
				if PlayersModule.PlayerCache[Entry.Model] ~= Entry then
					Highlight:Destroy()
					Highlights[Entry] = nil
				end
			end
			task.wait()
		end
	end)

	RunService.PreRender:Connect(function(DeltaTime)
		Library:UpdateWatermark()

		WorldModule:Update()
		ViewModelModule:Update()
		WeaponModsModule:Update()
		VisibilityModule:Update()

		PlayersModule.Target = Aiming.Aimbot_Enabled and Aiming.Aimbot_Type ~= "None" and PlayersModule:GetTarget()
		PlayersModule.RageTarget = Aiming.RageBot_Enabled and PlayersModule:GetTarget(true)

		ImDrawing.NewFrame()
		AimbotModule:Update(DeltaTime)
		ESPModule:Update()
		FXModule:Update()
		ImDrawing.EndFrame()

		TriggerBotModule:Update()
		KnifeAuraModule:Update()
	end)
end)
