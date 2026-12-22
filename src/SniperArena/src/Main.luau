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
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ns__Brand = "PhantomWare Modified"

local ns__PingItem
do
	local Ok, Stats = pcall(game.GetService, game, "Stats")
	if Ok and Stats then
		local Network = Stats:FindFirstChild("Network")
		local Server = Network and Network:FindFirstChild("ServerStatsItem")
		ns__PingItem = Server and Server:FindFirstChild("Data Ping")
	end
end

local function ns__Latency()
	if not ns__PingItem then
		return 0
	end
	local Ok, Value = pcall(ns__PingItem.GetValue, ns__PingItem)
	if not Ok or type(Value) ~= "number" or Value ~= Value then
		return 0
	end
	return math.clamp(Value, 0, 1000) * 0.001
end

local function ns__rebrand(Source)
	Source = Source:gsub('"PhantomWare"', '"' .. ns__Brand .. '"')
	Source = Source:gsub('"PhantomWare | ', '"' .. ns__Brand .. ' | ')

	Source = Source:gsub('FontColor = Color3%.fromRGB%(255, 255, 255%)', 'FontColor = Color3.fromRGB(214, 219, 229)', 1)
	Source = Source:gsub('MainColor = Color3%.fromRGB%(28, 28, 28%)', 'MainColor = Color3.fromRGB(22, 23, 29)', 1)
	Source = Source:gsub('BackgroundColor = Color3%.fromRGB%(20, 20, 20%)', 'BackgroundColor = Color3.fromRGB(11, 11, 14)', 1)
	Source = Source:gsub('AccentColor = Color3%.fromRGB%(127, 0, 255%)', 'AccentColor = Color3.fromRGB(56, 122, 213)', 1)
	Source = Source:gsub('OutlineColor = Color3%.fromRGB%(50, 50, 50%)', 'OutlineColor = Color3.fromRGB(44, 47, 58)', 1)
	Source = Source:gsub('RiskColor = Color3%.fromRGB%(255, 50, 50%)', 'RiskColor = Color3.fromRGB(226, 76, 76)', 1)

	Source = Source:gsub('Toggle%(RageBotDependencyBox, "RageBot_SpoofScope", "Spoof Scope"%)', table.concat({
		'Toggle(RageBotDependencyBox, "RageBot_SpoofScope", "Spoof Scope")',
		'local ns__ExtrapolationMenu = Toggle(RageBotDependencyBox, "RageBot_Extrapolation", "Extrapolation"):AddSettingsMenu("Extrapolation Settings")',
		'Slider(ns__ExtrapolationMenu, "RageBot_ExtrapolationAmount", "Amount", 0, 200, 0)',
		'Toggle(ns__ExtrapolationMenu, "RageBot_ExtrapolationPing", "Include Ping")',
		'Toggle(ns__ExtrapolationMenu, "RageBot_ExtrapolationAuto", "Auto Prediction")',
		'Slider(ns__ExtrapolationMenu, "RageBot_ExtrapolationAutoGain", "Auto Gain", 1, 100, 0)',
		'Slider(Toggle(RageBotDependencyBox, "RageBot_Backtrack", "Backtrack"):AddSettingsMenu("Backtrack Settings"), "RageBot_BacktrackTime", "Time (ms)", 0, 1000, 0)'
	}, "\n"), 1)

	Source = Source:gsub('local Combat = VisualsTab:AddRightGroupbox%("Combat"%)', table.concat({
		'local Combat = VisualsTab:AddRightGroupbox("Combat")',
		'local ns__PreviewBox = VisualsTab:AddRightGroupbox("ESP Preview")',
		'Library.ns__PreviewBox = ns__PreviewBox'
	}, "\n"), 1)

	Source = Source:gsub('Slider%(Flashlight, "Lighting_FlashlightAngle", "Angle", 0, 180%)', table.concat({
		'Slider(Flashlight, "Lighting_FlashlightAngle", "Angle", 0, 180)',
		'WorldTab:AddDivider()',
		'Slider(Toggle(WorldTab, "World_Time", "Time Changer"):AddSettingsMenu("Time Settings"), "World_TimeValue", "Time", 0, 24, 0)',
		'Slider(Toggle(WorldTab, "World_Brightness", "Brightness"):AddSettingsMenu("Brightness Settings"), "World_BrightnessValue", "Amount", 0, 10, 1)',
		'Color(Toggle(WorldTab, "World_Ambient", "Ambient"):AddSettingsMenu("Ambient Settings"), "World_AmbientColor")',
		'local ns__FogMenu = Toggle(WorldTab, "World_Fog", "Fog"):AddSettingsMenu("Fog Settings")',
		'Slider(ns__FogMenu, "World_FogStart", "Start", 0, 1000, 0)',
		'Slider(ns__FogMenu, "World_FogEnd", "End", 0, 2000, 0)',
		'Color(ns__FogMenu:AddLabel("Color"), "World_FogColor")',
		'local ns__AtmosphereMenu = Toggle(WorldTab, "World_Atmosphere", "Atmosphere"):AddSettingsMenu("Atmosphere Settings")',
		'Slider(ns__AtmosphereMenu, "World_AtmosphereDensity", "Density", 0, 1, 2)',
		'Slider(ns__AtmosphereMenu, "World_AtmosphereOffset", "Offset", 0, 1, 2)',
		'Slider(ns__AtmosphereMenu, "World_AtmosphereGlare", "Glare", 0, 10, 1)',
		'Slider(ns__AtmosphereMenu, "World_AtmosphereHaze", "Haze", 0, 10, 1)',
		'Color(ns__AtmosphereMenu:AddLabel("Color"), "World_AtmosphereColor")',
		'Color(ns__AtmosphereMenu:AddLabel("Decay"), "World_AtmosphereDecay")'
	}, "\n"), 1)

	Source = Source:gsub('Slider%(Toggle%(ViewModelTab, "ViewModel_WeaponSpin", "Weapon Spin"%):AddSettingsMenu%("Weapon Spin Settings"%), "ViewModel_SpinSpeed", "Speed", 1, 360%)', table.concat({
		'Slider(Toggle(ViewModelTab, "ViewModel_WeaponSpin", "Weapon Spin"):AddSettingsMenu("Weapon Spin Settings"), "ViewModel_SpinSpeed", "Speed", 1, 360)',
		'ViewModelTab:AddDivider()',
		'Slider(Toggle(ViewModelTab, "World_FOV", "Player FOV"):AddSettingsMenu("FOV Settings"), "World_FOVValue", "Field Of View", 1, 120, 0)'
	}, "\n"), 1)

	Source = Source:gsub('local Settings_UserInterface = SettingsTab:AddLeftGroupbox%("User Interface"%)', table.concat({
		'local Settings_UserInterface = SettingsTab:AddLeftGroupbox("User Interface")',
		'Settings_UserInterface:AddDropdown("UIFont", {Text = "UI Font", Values = {"Default", "Minecraftia"}, Default = 1, Callback = function(Value)',
		'	local Handler = getgenv and getgenv().ns__SetUIFont',
		'	if Handler then Handler(Value) end',
		'end})'
	}, "\n"), 1)

	Source = Source:gsub('Slider%(HitParticlesMenu, "Combat_HitParticleSize", "Size", 0%.5, 3, 1, {Suffix = "x"}%)', table.concat({
		'Slider(HitParticlesMenu, "Combat_HitParticleSize", "Size", 0.5, 3, 1, {Suffix = "x"})',
		'local ns__KillEffectMenu = Toggle(Combat, "Combat_KillEffect", "Kill Effect"):AddSettingsMenu("Kill Effect Settings")',
		'Dropdown(ns__KillEffectMenu, "Combat_KillEffectHit", "Body Shot", {"None", "Particles", "Sparkles", "Sparks", "Snow", "Music"})',
		'Dropdown(ns__KillEffectMenu, "Combat_KillEffectHeadshot", "Headshot", {"None", "Particles", "Sparkles", "Sparks", "Snow", "Music"})',
		'Dropdown(ns__KillEffectMenu, "Combat_KillEffectKill", "Kill", {"None", "Particles", "Sparkles", "Sparks", "Snow", "Music"})',
		'Slider(ns__KillEffectMenu, "Combat_KillEffectScale", "Scale", 0.1, 5, 1, {Suffix = "x"})',
		'Slider(ns__KillEffectMenu, "Combat_KillEffectAmount", "Amount", 0.1, 5, 1, {Suffix = "x"})',
		'Toggle(ns__KillEffectMenu, "Combat_KillEffectUseColor", "Override Color")',
		'Color(ns__KillEffectMenu:AddLabel("Effect Color"), "Combat_KillEffectColor")',
		'local ns__HitSoundMenu = Toggle(Combat, "Combat_HitSound", "Hit Sound"):AddSettingsMenu("Hit Sound Settings")',
		'Dropdown(ns__HitSoundMenu, "Combat_HitSoundHit", "Body Shot", {"None", "Bubble", "Neverlose", "Osu", "Primordial", "Rifk7", "Rust", "Sparkle"})',
		'Dropdown(ns__HitSoundMenu, "Combat_HitSoundHeadshot", "Headshot", {"None", "Bubble", "Neverlose", "Osu", "Primordial", "Rifk7", "Rust", "Sparkle"})',
		'Dropdown(ns__HitSoundMenu, "Combat_HitSoundKill", "Kill", {"None", "Bubble", "Neverlose", "Osu", "Primordial", "Rifk7", "Rust", "Sparkle"})',
		'Slider(ns__HitSoundMenu, "Combat_HitSoundVolume", "Volume", 0, 3, 2)',
		'local ns__PulseMenu = Toggle(Combat, "Combat_PulseMarker", "Pulse Hit Marker"):AddSettingsMenu("Pulse Hit Marker Settings")',
		'Slider(ns__PulseMenu, "Combat_PulseMarkerThickness", "Thickness", 1, 6, 0)',
		'Slider(ns__PulseMenu, "Combat_PulseMarkerDuration", "Duration", 0.2, 2, 2, {Suffix = "s"})',
		'Color(ns__PulseMenu:AddLabel("Hit"), "Combat_PulseMarkerHitColor")',
		'Color(ns__PulseMenu:AddLabel("Headshot"), "Combat_PulseMarkerHeadshotColor")',
		'Color(ns__PulseMenu:AddLabel("Outline"), "Combat_PulseMarkerOutlineColor")',
		'local ns__DamageMenu = Toggle(Combat, "Combat_DamageNumbers", "3D Damage Numbers"):AddSettingsMenu("3D Damage Number Settings")',
		'Slider(ns__DamageMenu, "Combat_DamageNumberLifetime", "Lifetime", 0.3, 3, 1, {Suffix = "s"})',
		'Slider(ns__DamageMenu, "Combat_DamageNumberSize", "Size", 10, 28, 0)',
		'Toggle(ns__DamageMenu, "Combat_DamageNumberFloat", "Float Up")',
		'Color(ns__DamageMenu:AddLabel("Color"), "Combat_DamageNumberColor")',
		'Color(ns__DamageMenu:AddLabel("Headshot"), "Combat_DamageNumberHeadshotColor")',
		'Color(ns__DamageMenu:AddLabel("Outline"), "Combat_DamageNumberOutlineColor")',
		'local ns__HitChamsMenu = Toggle(Combat, "Combat_HitChams", "Hit Chams"):AddSettingsMenu("Hit Cham Settings")',
		'Slider(ns__HitChamsMenu, "Combat_HitChamsLifetime", "Lifetime", 0.5, 5, 1, {Suffix = "s"})',
		'Dropdown(ns__HitChamsMenu, "Combat_HitChamsDisappearing", "Disappearing", {"Default", "Fade"})',
		'Toggle(ns__HitChamsMenu, "Combat_HitChamsBehindWalls", "Behind Walls")',
		'Toggle(ns__HitChamsMenu, "Combat_HitChamsLastOnly", "Last Shot Only")',
		'Color(ns__HitChamsMenu:AddLabel("Color"), "Combat_HitChamsColor")'
	}, "\n"), 1)

	Source = Source:gsub('"Tracer Type", {"Beam", "Wavy Beam"}', '"Tracer Type", {"Beam", "Wavy Beam", "Adornment", "Styled: Default", "Styled: Laser", "Styled: Trail"}')

	Source = Source:gsub('Toggle%(HitLogsMenu, "HitLogs_ShowPart", "Show Part"%)', table.concat({
		'Toggle(HitLogsMenu, "HitLogs_ShowPart", "Show Part")',
		'Dropdown(HitLogsMenu, "HitLogs_Position", "Position", {"Bottom Center", "Notification"})',
		'Slider(HitLogsMenu, "HitLogs_Duration", "Duration", 0.5, 10, 1, {Suffix = "s"})',
		'Slider(HitLogsMenu, "HitLogs_Size", "Text Size", 8, 28, 0)',
		'Slider(HitLogsMenu, "HitLogs_Spacing", "Spacing", 0, 20, 0)',
		'Slider(HitLogsMenu, "HitLogs_Offset", "Bottom Offset", 20, 500, 0)',
		'Color(HitLogsMenu:AddLabel("Text Color"), "HitLogs_Color")',
		'Color(HitLogsMenu:AddLabel("Outline"), "HitLogs_OutlineColor")'
	}, "\n"), 1)

	return Source
end

local Library = loadstring(ns__rebrand(game:HttpGet("https://raw.githubusercontent.com/brskofdp/PhantomWare-Modified/refs/heads/main/src/SniperArena/src/libs/UI.luau")))()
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
	RageBot_SpoofScope = false,

	RageBot_Extrapolation = false,
	RageBot_ExtrapolationAmount = 100,
	RageBot_ExtrapolationPing = true,
	RageBot_ExtrapolationAuto = false,
	RageBot_ExtrapolationAutoGain = 15,

	RageBot_Backtrack = false,
	RageBot_BacktrackTime = 200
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
	World_Time = false,
	World_TimeValue = 14,

	World_Brightness = false,
	World_BrightnessValue = 2,

	World_Ambient = false,
	World_AmbientColor = Color3.fromRGB(70, 70, 90),

	World_Fog = false,
	World_FogStart = 0,
	World_FogEnd = 700,
	World_FogColor = Color3.fromRGB(140, 150, 170),

	World_Atmosphere = false,
	World_AtmosphereDensity = 0.3,
	World_AtmosphereOffset = 0.25,
	World_AtmosphereGlare = 0,
	World_AtmosphereHaze = 0,
	World_AtmosphereColor = Color3.fromRGB(199, 170, 107),
	World_AtmosphereDecay = Color3.fromRGB(106, 112, 125),

	World_FOV = false,
	World_FOVValue = 70,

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

	Combat_KillEffect = false,
	Combat_KillEffectHit = "Sparks",
	Combat_KillEffectHeadshot = "Sparkles",
	Combat_KillEffectKill = "Particles",
	Combat_KillEffectUseColor = false,
	Combat_KillEffectColor = Color3.fromRGB(200, 186, 160),
	Combat_KillEffectScale = 1,
	Combat_KillEffectAmount = 1,

	Combat_PulseMarker = false,
	Combat_PulseMarkerHitColor = Color3.fromRGB(225, 225, 225),
	Combat_PulseMarkerHeadshotColor = Color3.fromRGB(220, 95, 95),
	Combat_PulseMarkerOutlineColor = Color3.fromRGB(18, 18, 18),
	Combat_PulseMarkerThickness = 2,
	Combat_PulseMarkerDuration = 0.75,

	Combat_DamageNumbers = false,
	Combat_DamageNumberColor = Color3.fromRGB(245, 245, 245),
	Combat_DamageNumberHeadshotColor = Color3.fromRGB(255, 96, 96),
	Combat_DamageNumberOutlineColor = Color3.fromRGB(10, 10, 12),
	Combat_DamageNumberLifetime = 0.9,
	Combat_DamageNumberSize = 18,
	Combat_DamageNumberFloat = true,

	Combat_HitChams = false,
	Combat_HitChamsColor = Color3.fromRGB(195, 110, 110),
	Combat_HitChamsLifetime = 1,
	Combat_HitChamsBehindWalls = true,
	Combat_HitChamsLastOnly = false,
	Combat_HitChamsDisappearing = "Default",

	Combat_HitSound = false,
	Combat_HitSoundHit = "Bubble",
	Combat_HitSoundHeadshot = "Osu",
	Combat_HitSoundKill = "Neverlose",
	Combat_HitSoundVolume = 0.5,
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
	HitLogs_Position = "Bottom Center",
	HitLogs_Duration = 3,
	HitLogs_Size = 14,
	HitLogs_Spacing = 4,
	HitLogs_Color = Color3.fromRGB(235, 238, 245),
	HitLogs_OutlineColor = Color3.fromRGB(10, 10, 12),
	HitLogs_Offset = 120,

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

local BacktrackSlots = 72
local AutoPredict = {Scale = 1, Applied = 0, Samples = {}}

function PlayersModule:RecordHistory()
	if not Aiming.RageBot_Backtrack then
		return
	end

	local Now = workspace:GetServerTimeNow()
	for _,Entry in ipairs(self.Players) do
		local Root = Entry.Root or Entry.Body or Entry.Head
		if Root and Root.Parent then
			local History = Entry.History
			if not History then
				History = {Index = 0, Count = 0, Items = table.create(BacktrackSlots)}
				for Slot = 1, BacktrackSlots do
					History.Items[Slot] = {Time = 0, Position = Vector3.zero}
				end
				Entry.History = History
			end

			local Index = History.Index % BacktrackSlots + 1
			local Item = History.Items[Index]
			Item.Time, Item.Position = Now, Root.Position
			History.Index = Index
			if History.Count < BacktrackSlots then
				History.Count += 1
			end
		end
	end
end

function PlayersModule:SelectBacktrack(Entry, Origin, Position)
	if not Aiming.RageBot_Backtrack then
		return
	end

	local History = Entry.History
	if not History or History.Count == 0 then
		return
	end

	local Window = math.clamp(Aiming.RageBot_BacktrackTime, 0, 1000) * 0.001
	if Window <= 0 then
		return
	end

	local Root = Entry.Root or Entry.Body or Entry.Head
	if not Root or not Root.Parent then
		return
	end

	local Now = workspace:GetServerTimeNow()
	local Offset = Position - Root.Position
	local Best, BestTime

	for Step = 0, History.Count - 1 do
		local Index = (History.Index - Step - 1) % BacktrackSlots + 1
		local Item = History.Items[Index]
		local Age = Now - Item.Time
		if Age > Window then
			break
		end

		if Age > 0 then
			local Candidate = Item.Position + Offset
			local Delta = Candidate - Origin
			if Delta.Magnitude > 0 then
				local Hit = workspace:Raycast(Origin, Delta, VisibilityModule.Params)
				if not Hit or EntityService.FetchEntity(Hit.Instance) == Entry.Entity then
					Best, BestTime = Candidate, Item.Time
				end
			end
		end
	end

	return Best, BestTime
end

function PlayersModule:RecordPrediction(Root, Base, Velocity, RawLead, UsedScale)
	if not Aiming.RageBot_ExtrapolationAuto or RawLead <= 0 then
		return
	end

	local Samples = AutoPredict.Samples
	if #Samples >= 24 then
		return
	end

	Samples[#Samples + 1] = {
		Root = Root,
		Base = Base,
		Velocity = Velocity,
		RawLead = RawLead,
		Deadline = os.clock() + RawLead * UsedScale
	}
end

function PlayersModule:UpdatePrediction()
	local Samples = AutoPredict.Samples
	if #Samples == 0 then
		return
	end

	local Now = os.clock()
	local Gain = math.clamp(Aiming.RageBot_ExtrapolationAutoGain, 1, 100) * 0.01
	local Debug = Shared.ns__ExtrapolationDebug

	for Index = #Samples, 1, -1 do
		local Sample = Samples[Index]
		if Now >= Sample.Deadline then
			table.remove(Samples, Index)

			local Root = Sample.Root
			if Root and Root.Parent then
				local Ok, Actual = pcall(function()
					return Root.Position
				end)
				local VelOk, Current = pcall(function()
					return Root.AssemblyLinearVelocity
				end)

				if Ok and VelOk and typeof(Actual) == "Vector3" and typeof(Current) == "Vector3" then
					local Speed = Sample.Velocity.Magnitude
					local NowSpeed = Current.Magnitude
					if Speed > 0.1 and NowSpeed > 0.1 then
						local Unit = Sample.Velocity / Speed
						if Unit:Dot(Current / NowSpeed) > 0.7 then
							local Travelled = (Actual - Sample.Base):Dot(Unit)
							local Ideal = Travelled / Speed
							if Ideal == Ideal and Ideal > 0 and Ideal < 2 then
								local Wanted = math.clamp(Ideal / Sample.RawLead, 0.1, 3)
								AutoPredict.Scale = math.clamp(AutoPredict.Scale + (Wanted - AutoPredict.Scale) * Gain, 0.1, 3)
								AutoPredict.Applied += 1
							end
						end
					end
				end
			end
		end
	end

	if Debug then
		Debug.AutoScale = AutoPredict.Scale
		Debug.AutoApplied = AutoPredict.Applied
		Debug.AutoPending = #Samples
	end
end

function PlayersModule:Extrapolate(Entry, Position, Origin)
	if not Aiming.RageBot_Extrapolation then
		return Position
	end

	local Scale = Aiming.RageBot_ExtrapolationAmount * 0.01
	if Aiming.RageBot_ExtrapolationAuto then
		Scale = AutoPredict.Scale
	end
	if Scale <= 0 then
		return Position
	end

	local Root = Entry.Root or Entry.Body or Entry.Head
	if not Root or not Root.Parent then
		return Position
	end

	local Ok, Velocity = pcall(function()
		return Root.AssemblyLinearVelocity
	end)

	if not Ok or typeof(Velocity) ~= "Vector3" then
		return Position
	end

	local Speed = Velocity.Magnitude
	local Debug = Shared.ns__ExtrapolationDebug
	if Debug then
		Debug.Calls += 1
		Debug.LastSpeed = Speed
	end

	if Speed ~= Speed or Speed < 0.1 or Speed > 1000 then
		if Debug then
			Debug.Rejected += 1
		end
		return Position
	end

	local Lead = 0
	local BulletSpeed = GameConfig.Combat and GameConfig.Combat.BulletSpeed
	if type(BulletSpeed) == "number" and BulletSpeed > 0 then
		Lead += (Position - Origin).Magnitude / BulletSpeed
	end

	if Aiming.RageBot_ExtrapolationPing then
		Lead += ns__Latency()
	end

	local RawLead = Lead
	Lead *= Scale
	if Lead ~= Lead or Lead <= 0 or Lead > 2 then
		return Position
	end

	self:RecordPrediction(Root, Position, Velocity, RawLead, Scale)

	local Predicted = Position + Velocity * Lead
	if Predicted ~= Predicted then
		return Position
	end

	if Debug then
		Debug.Applied += 1
		Debug.LastLead = Lead
	end

	return Predicted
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

local BoxCornerOffsets = {
	Vector3.new(-1, -1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, 1, -1), Vector3.new(1, 1, -1),
	Vector3.new(-1, -1, 1), Vector3.new(1, -1, 1), Vector3.new(-1, 1, 1), Vector3.new(1, 1, 1)
}

local WorldTabModule = {Saved = {}}

function WorldTabModule:Init()
	local Existing = Lighting:FindFirstChildOfClass("Atmosphere")
	self.ExistingAtmosphere = Existing
	self.OwnsAtmosphere = false
end

function WorldTabModule:SaveLighting(Name)
	if self.Saved[Name] == nil then
		self.Saved[Name] = Lighting[Name]
	end
end

function WorldTabModule:RestoreLighting(Names)
	for _,Name in ipairs(Names) do
		local Value = self.Saved[Name]
		if Value ~= nil then
			Lighting[Name] = Value
			self.Saved[Name] = nil
		end
	end
end

function WorldTabModule:UpdateEnvironment()
	if Visuals.World_Time then
		self:SaveLighting("ClockTime")
		Lighting.ClockTime = Visuals.World_TimeValue
	else
		self:RestoreLighting({"ClockTime"})
	end

	if Visuals.World_Brightness then
		self:SaveLighting("Brightness")
		Lighting.Brightness = Visuals.World_BrightnessValue
	else
		self:RestoreLighting({"Brightness"})
	end

	if Visuals.World_Ambient then
		self:SaveLighting("Ambient")
		self:SaveLighting("OutdoorAmbient")
		Lighting.Ambient = Visuals.World_AmbientColor
		Lighting.OutdoorAmbient = Visuals.World_AmbientColor
	else
		self:RestoreLighting({"Ambient", "OutdoorAmbient"})
	end

	if Visuals.World_Fog then
		self:SaveLighting("FogStart")
		self:SaveLighting("FogEnd")
		self:SaveLighting("FogColor")
		Lighting.FogStart = Visuals.World_FogStart
		Lighting.FogEnd = Visuals.World_FogEnd
		Lighting.FogColor = Visuals.World_FogColor
	else
		self:RestoreLighting({"FogStart", "FogEnd", "FogColor"})
	end

	self:UpdateAtmosphere()
end

function WorldTabModule:UpdateAtmosphere()
	if not Visuals.World_Atmosphere then
		self:ReleaseAtmosphere()
		return
	end

	local Atmosphere = self.Atmosphere
	if not Atmosphere or not Atmosphere.Parent then
		Atmosphere = self.ExistingAtmosphere
		if Atmosphere and Atmosphere.Parent == Lighting then
			self.OwnsAtmosphere = false
			if self.AtmosphereSaved == nil then
				self.AtmosphereSaved = {
					Density = Atmosphere.Density,
					Offset = Atmosphere.Offset,
					Glare = Atmosphere.Glare,
					Haze = Atmosphere.Haze,
					Color = Atmosphere.Color,
					Decay = Atmosphere.Decay
				}
			end
		else
			Atmosphere = Protected[Instance.new("Atmosphere")]
			Atmosphere.Name = "ns__WorldAtmosphere"
			Atmosphere.Parent = Lighting
			self.OwnsAtmosphere = true
		end
		self.Atmosphere = Atmosphere
	end

	Atmosphere.Density = Visuals.World_AtmosphereDensity
	Atmosphere.Offset = Visuals.World_AtmosphereOffset
	Atmosphere.Glare = Visuals.World_AtmosphereGlare
	Atmosphere.Haze = Visuals.World_AtmosphereHaze
	Atmosphere.Color = Visuals.World_AtmosphereColor
	Atmosphere.Decay = Visuals.World_AtmosphereDecay
end

function WorldTabModule:ReleaseAtmosphere()
	local Atmosphere = self.Atmosphere
	if not Atmosphere then
		return
	end

	if self.OwnsAtmosphere then
		Atmosphere:Destroy()
	elseif Atmosphere.Parent and self.AtmosphereSaved then
		Atmosphere.Density = self.AtmosphereSaved.Density
		Atmosphere.Offset = self.AtmosphereSaved.Offset
		Atmosphere.Glare = self.AtmosphereSaved.Glare
		Atmosphere.Haze = self.AtmosphereSaved.Haze
		Atmosphere.Color = self.AtmosphereSaved.Color
		Atmosphere.Decay = self.AtmosphereSaved.Decay
	end

	self.Atmosphere = nil
	self.AtmosphereSaved = nil
	self.OwnsAtmosphere = false
end

function WorldTabModule:UpdateFOV()
	local ActiveCamera = workspace.CurrentCamera
	if not ActiveCamera then
		return
	end

	if Visuals.World_FOV then
		if not self.FOVSaved then
			self.FOVSaved = ActiveCamera.FieldOfView
		end
		ActiveCamera.FieldOfView = Visuals.World_FOVValue
	elseif self.FOVSaved then
		ActiveCamera.FieldOfView = self.FOVSaved
		self.FOVSaved = nil
	end
end

function WorldTabModule:Update()
	self:UpdateEnvironment()
	self:UpdateFOV()
end

function WorldTabModule:Unload()
	self:RestoreLighting({"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "FogStart", "FogEnd", "FogColor"})
	self:ReleaseAtmosphere()

	local ActiveCamera = workspace.CurrentCamera
	if ActiveCamera and self.FOVSaved then
		ActiveCamera.FieldOfView = self.FOVSaved
		self.FOVSaved = nil
	end
end

local UIFontModule = {Original = {}}

function UIFontModule:BuildFace()
	if self.Face ~= nil then
		return self.Face
	end

	self.Face = false
	if not (getcustomasset and writefile and isfile) then
		return false
	end
	if not isfile("Minecraftia.ttf") then
		return false
	end

	local AssetOk, Asset = pcall(getcustomasset, "Minecraftia.ttf")
	if not AssetOk or type(Asset) ~= "string" then
		return false
	end

	local Family = string.format('{"name":"Minecraftia","faces":[{"style":"Normal","assetId":"%s","name":"Regular","weight":400}]}', Asset)
	if not pcall(writefile, "ns__Minecraftia.font", Family) then
		return false
	end

	local FamilyOk, FamilyAsset = pcall(getcustomasset, "ns__Minecraftia.font")
	if not FamilyOk or type(FamilyAsset) ~= "string" then
		return false
	end

	local FaceOk, Face = pcall(Font.new, FamilyAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	if not FaceOk then
		return false
	end

	self.Face = Face
	return Face
end

function UIFontModule:Apply(Value)
	local Root = Library and Library.ScreenGui
	if not Root or not Root.Parent then
		return
	end

	local Face = Value == "Minecraftia" and self:BuildFace() or nil
	if Value == "Minecraftia" and not Face then
		Library:Notify("Minecraftia.ttf not available", 4)
		return
	end

	for _,Object in ipairs(Root:GetDescendants()) do
		if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
			if self.Original[Object] == nil then
				self.Original[Object] = Object.FontFace
			end
			Object.FontFace = Face or self.Original[Object]
		end
	end

	self.Current = Value
end

function UIFontModule:CenterTitle()
	local Root = Library and Library.ScreenGui
	if not Root or not Root.Parent then
		return
	end

	for _,Object in ipairs(Root:GetDescendants()) do
		if Object:IsA("TextLabel") and Object.Text:find(ns__Brand, 1, true) and Object.Text:find("discord", 1, true) then
			Object.Position = UDim2.new(0, 0, 0, 0)
			Object.Size = UDim2.new(1, 0, 0, 25)
			Object.TextXAlignment = Enum.TextXAlignment.Center
			return Object
		end
	end
end

local UIBackdropModule = {}

function UIBackdropModule:Init()
	local Blur = Protected[Instance.new("BlurEffect")]
	Blur.Name = "ns__MenuBlur"
	Blur.Size = 0
	Blur.Enabled = false
	Blur.Parent = Lighting
	self.Blur = Blur

	local Gui = Protected[Instance.new("ScreenGui")]
	Gui.Name = "ns__MenuBackdrop"
	Gui.ResetOnSpawn = false
	Gui.IgnoreGuiInset = true
	Gui.Enabled = false
	Gui.DisplayOrder = ((Library and Library.ScreenGui and Library.ScreenGui.DisplayOrder) or 100) - 1
	Gui.Parent = CoreGui
	self.Gui = Gui

	local Image = Protected[Instance.new("ImageLabel")]
	Image.Name = "Logo"
	Image.AnchorPoint = Vector2.new(0.5, 0.5)
	Image.Position = UDim2.fromScale(0.5, 0.5)
	Image.Size = UDim2.fromOffset(360, 335)
	Image.BackgroundTransparency = 1
	Image.ImageTransparency = 0.12
	Image.ScaleType = Enum.ScaleType.Fit
	Image.Visible = false
	Image.Parent = Gui
	self.Image = Image

	if getcustomasset and isfile and isfile("ns__Logo.png") then
		local Ok, Asset = pcall(getcustomasset, "ns__Logo.png")
		if Ok and type(Asset) == "string" then
			Image.Image = Asset
			Image.Visible = true
			self.Loaded = true
		end
	end
end

function UIBackdropModule:Update()
	local Blur, Gui = self.Blur, self.Gui
	if not Blur or not Blur.Parent or not Gui or not Gui.Parent then
		return
	end

	local Open = (Library and Library.Toggled) and true or false
	if Open == self.Shown then
		return
	end

	self.Shown = Open
	Blur.Enabled = Open
	Blur.Size = Open and 18 or 0
	Gui.Enabled = Open and self.Loaded == true
end

function UIBackdropModule:Unload()
	if self.Blur then
		self.Blur:Destroy()
		self.Blur = nil
	end
	if self.Gui then
		self.Gui:Destroy()
		self.Gui = nil
	end
	self.Shown = nil
end

local ESPPreviewModule = {Angle = 0, TagCache = {}}

function ESPPreviewModule:Init()
	self.GuiService = game:GetService("GuiService")

	local Box = Library and Library.ns__PreviewBox
	local Container = Box and Box.Container
	if not Container or not Container.Parent then
		return
	end
	self.Box = Box

	local Viewport = Protected[Instance.new("ViewportFrame")]
	Viewport.Name = "ns__ESPPreview"
	Viewport.Size = UDim2.new(1, -4, 0, 200)
	Viewport.LayoutOrder = 50
	Viewport.ZIndex = 5
	Viewport.BackgroundColor3 = Library.BackgroundColor
	Viewport.BorderColor3 = Library.OutlineColor
	Viewport.BorderSizePixel = 1
	Viewport.Ambient = Color3.fromRGB(170, 170, 170)
	Viewport.LightColor = Color3.fromRGB(255, 255, 255)
	Viewport.LightDirection = Vector3.new(-0.3, -1, -0.6)
	Viewport.Parent = Container
	self.Viewport = Viewport

	pcall(Box.Resize, Box)

	local World = Protected[Instance.new("WorldModel")]
	World.Name = "World"
	World.Parent = Viewport
	self.World = World

	local ViewCamera = Protected[Instance.new("Camera")]
	ViewCamera.FieldOfView = 50
	ViewCamera.Parent = Viewport
	Viewport.CurrentCamera = ViewCamera
	self.ViewCamera = ViewCamera

	self:Rebuild()

	self.Connection = LocalPlayer.CharacterAdded:Connect(function()
		task.wait(1)
		self:Rebuild()
	end)
end

function ESPPreviewModule:Rebuild()
	if not self.World or not self.World.Parent then
		return
	end

	if self.Model then
		self.Model:Destroy()
		self.Model = nil
	end
	self.Parts = nil

	local Character = LocalPlayer.Character
	if not Character then
		return
	end

	local Restore = {}
	for _,Object in ipairs(Character:GetDescendants()) do
		if not Object.Archivable then
			Restore[#Restore + 1] = Object
			Object.Archivable = true
		end
	end

	local WasArchivable = Character.Archivable
	Character.Archivable = true

	local Ok, Clone = pcall(Character.Clone, Character)

	Character.Archivable = WasArchivable
	for _,Object in ipairs(Restore) do
		Object.Archivable = false
	end

	if not Ok or typeof(Clone) ~= "Instance" then
		return
	end

	for _,Object in ipairs(Clone:GetDescendants()) do
		if Object:IsA("BasePart") then
			Object.Anchored = true
			Object.CanCollide = false
			Object.CanQuery = false
			Object.CanTouch = false

			if Object.Transparency >= 1 and Object.Name ~= "HumanoidRootPart" then
				Object.Transparency = 0
			end
		elseif Object:IsA("BaseScript") then
			Object:Destroy()
		end
	end

	local Humanoid = Clone:FindFirstChildOfClass("Humanoid")
	if Humanoid then
		Humanoid:Destroy()
	end

	Clone.Name = "Preview"
	Clone.Parent = self.World
	Clone:PivotTo(CFrame.new(Vector3.zero))
	self.Model = Clone

	local Parts = {}
	for _,Name in ipairs(BodyPartNames) do
		local Part = Clone:FindFirstChild(Name, true)
		if Part and Part:IsA("BasePart") then
			Parts[Name] = Part
		end
	end
	self.Parts = Parts

	self:Frame()
end

function ESPPreviewModule:Frame()
	local Model, Viewport, Cam = self.Model, self.Viewport, self.ViewCamera
	if not (Model and Model.Parent and Viewport and Cam) then
		return
	end

	local Pivot, Size = Model:GetBoundingBox()
	self.Center = Pivot.Position

	local Height = math.max(Viewport.AbsoluteSize.Y, 1)
	local Aspect = Viewport.AbsoluteSize.X / Height
	local HalfVertical = math.tan(math.rad(Cam.FieldOfView) * 0.5)
	local HalfHorizontal = HalfVertical * Aspect

	local FitHeight = (Size.Y * 0.5) / math.max(HalfVertical, 0.01)
	local FitWidth = (Size.X * 0.5) / math.max(HalfHorizontal, 0.01)
	self.Radius = math.max(FitHeight, FitWidth, 2) * 1.16
end

function ESPPreviewModule:UpdateChams()
	local Model = self.Model
	if not Model or not Model.Parent then
		return
	end

	if not Visuals.ESPVisuals_HighlightChams then
		if self.Highlight then
			self.Highlight:Destroy()
			self.Highlight = nil
		end
		return
	end

	local Highlight = self.Highlight
	if not Highlight or not Highlight.Parent then
		Highlight = Protected[Instance.new("Highlight")]
		Highlight.Name = "ns__PreviewCham"
		Highlight.Adornee = Model
		Highlight.Parent = Model
		self.Highlight = Highlight
	end

	local Rendering = Visuals.ESPVisuals_HighlightChamRendering
	local Transparency = Visuals.ESPVisuals_HighlightChamTransparency
	Highlight.FillColor = Visuals.ESPVisuals_HighlightChamColor
	Highlight.OutlineColor = Visuals.ESPVisuals_HighlightChamColor
	Highlight.FillTransparency = Rendering.Fill and Transparency or 1
	Highlight.OutlineTransparency = Rendering.Outline and Transparency or 1
	Highlight.DepthMode = Visuals.ESPVisuals_HighlightChamOccluded and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
end

function ESPPreviewModule:IsShown()
	local Object = self.Viewport
	local Root = Library and Library.ScreenGui
	if not Object or not Root then
		return false
	end

	while Object and Object ~= Root do
		if Object:IsA("GuiObject") and not Object.Visible then
			return false
		end
		Object = Object.Parent
	end

	return Object == Root and Root.Enabled
end

function ESPPreviewModule:Project(World)
	local ViewCamera = self.ViewCamera
	local Relative = ViewCamera.CFrame:PointToObjectSpace(World)
	local Depth = -Relative.Z
	if Depth <= 0.05 then
		return nil
	end

	local Size = self.RectSize
	local TanHalf = math.tan(math.rad(ViewCamera.FieldOfView) * 0.5)
	local Aspect = Size.X / Size.Y
	local X = (Relative.X / (Depth * TanHalf * Aspect)) * 0.5 + 0.5
	local Y = (-Relative.Y / (Depth * TanHalf)) * 0.5 + 0.5
	local Origin = self.RectOrigin
	return Vector2.new(Origin.X + X * Size.X, Origin.Y + Y * Size.Y)
end

function ESPPreviewModule:Bounds()
	local Parts = self.Parts
	if not Parts then
		return nil
	end

	local MinX, MinY = math.huge, math.huge
	local MaxX, MaxY = -math.huge, -math.huge
	local Found = false

	for _,Part in next, Parts do
		if Part.Parent then
			local PartCFrame, HalfSize = Part.CFrame, Part.Size * 0.5
			for _,Corner in ipairs(BoxCornerOffsets) do
				local Point = self:Project(PartCFrame:PointToWorldSpace(Corner * HalfSize))
				if Point then
					Found = true
					if Point.X < MinX then
						MinX = Point.X
					end
					if Point.X > MaxX then
						MaxX = Point.X
					end
					if Point.Y < MinY then
						MinY = Point.Y
					end
					if Point.Y > MaxY then
						MaxY = Point.Y
					end
				end
			end
		end
	end

	if not Found then
		return nil
	end

	local Origin, Size = self.RectOrigin, self.RectSize
	local Left = math.clamp(MinX - 2, Origin.X, Origin.X + Size.X)
	local Right = math.clamp(MaxX + 2, Origin.X, Origin.X + Size.X)
	local Top = math.clamp(MinY - 2, Origin.Y, Origin.Y + Size.Y)
	local Bottom = math.clamp(MaxY + 2, Origin.Y, Origin.Y + Size.Y)

	if Right <= Left or Bottom <= Top then
		return nil
	end
	return Left, Top, Right, Bottom
end

function ESPPreviewModule:DrawBox(Left, Top, Right, Bottom)
	local Color, Width = Visuals.ESPVisuals_BoxColor, Visuals.ESPVisuals_BoxThickness
	local Opacity = 1 - Visuals.ESPVisuals_BoxTransparency

	if Visuals.ESPVisuals_BoxStyle == "Full" then
		ImDrawing.Box(false, Vector2.new(Left, Top), Vector2.new(Right - Left, Bottom - Top), Color, Width, Opacity)
		return
	end

	local Length = math.min(Right - Left, Bottom - Top) * 0.25
	for _,Corner in ipairs(BoxCorners) do
		local CornerX, CornerY = Corner.X, Corner.Y
		local Point = Vector2.new(CornerX == 1 and Left or Right, CornerY == 1 and Top or Bottom)
		ImDrawing.Line(Point, Point + Vector2.new(Length * CornerX, 0), Color, Width, Opacity)
		ImDrawing.Line(Point, Point + Vector2.new(0, Length * CornerY), Color, Width, Opacity)
	end
end

function ESPPreviewModule:DrawHealthbar(Left, Top, Right, Bottom, Ratio)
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

	if Ratio <= 0 then
		return
	end

	local FillHeight = Horizontal and Height - 2 or math.max(1, math.floor((Height - 2) * Ratio))
	local FillWidth = Horizontal and math.max(1, math.floor((Width - 2) * Ratio)) or Width - 2
	local FillColor = Visuals.ESPVisuals_HealthbarStyle == "Health" and Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 60), Ratio) or Visuals.ESPVisuals_HealthbarColor
	ImDrawing.Box(true, Point + Vector2.new(1, Horizontal and 1 or Height - FillHeight - 1), Vector2.new(FillWidth, FillHeight), FillColor, 1, Opacity, 2)
end

function ESPPreviewModule:DrawTags(Left, Top, Right, Bottom, Health, Distance)
	local Elements = Visuals.ESPVisuals_ElementTagElements
	local Cache = self.TagCache
	table.clear(Cache)

	if Elements.Name then
		table.insert(Cache, LocalPlayer.DisplayName)
	end
	if Elements.Health then
		table.insert(Cache, string.format("[%d health]", Health))
	end
	if Elements.Distance then
		table.insert(Cache, string.format("[%d studs]", Distance))
	end

	if #Cache == 0 then
		return
	end

	local Size = math.floor(Visuals.ESPVisuals_ElementTagSize * (0.75 + math.min(1, (Bottom - Top) / 100) * 0.25) + 0.5)
	local Position = Visuals.ESPVisuals_ElementTagPosition
	local Side = Position == "Left" or Position == "Right"
	local Text = table.concat(Cache, Side and "\n" or " ")
	local Width, Height = Library:GetTextBounds(Text, Enum.Font.Arimo, Size)
	local Padding = Visuals.ESPVisuals_Healthbars and Visuals.ESPVisuals_HealthbarPosition == Position and Visuals.ESPVisuals_HealthbarWidth + 6 or 3
	local X, Y = (Left + Right) * 0.5, Position == "Bottom" and Bottom + Padding or Top - Height - Padding
	if Side then
		X = Position == "Left" and Left - Padding - Width * 0.5 or Right + Padding + Width * 0.5
		Y = (Top + Bottom - Height) * 0.5
	end
	ImDrawing.Text(Vector2.new(X, Y), Text, Visuals.ESPVisuals_ElementTagColor, Size, 1 - Visuals.ESPVisuals_ElementTagTransparency)
end

function ESPPreviewModule:DrawSkeleton()
	local Parts = self.Parts
	local Color, Thickness = Visuals.ESPVisuals_SkeletonColor, Visuals.ESPVisuals_SkeletonThickness
	local Opacity = 1 - Visuals.ESPVisuals_SkeletonTransparency

	for _,Bones in ipairs(SkeletonBones) do
		for Index = 1, #Bones - 1 do
			local From, To = Parts[Bones[Index]], Parts[Bones[Index + 1]]
			if From and To and From.Parent and To.Parent then
				local A, B = self:Project(From.Position), self:Project(To.Position)
				if A and B then
					ImDrawing.Line(A, B, Color, Thickness, Opacity)
				end
			end
		end
	end

	local Head = Parts.Head
	if Head and Head.Parent and Visuals.ESPVisuals_SkeletonHeadDot then
		local Point = self:Project(Head.Position)
		if Point then
			ImDrawing.Circle(true, Point, 2.5, Color, 1, Opacity)
		end
	end
end

function ESPPreviewModule:DrawTracer()
	local Parts = self.Parts
	local Head = Parts.Head
	local Target = Visuals.ESPVisuals_TracerPart == "Head" and Head or Parts.UpperTorso or Parts.LowerTorso or Head
	if not Target or not Target.Parent then
		return
	end

	local Position = Target.Position
	if Visuals.ESPVisuals_TracerPart == "Neck" and Head and Head.Parent then
		Position = Head.CFrame:PointToWorldSpace(Vector3.new(0, -Head.Size.Y * 0.5, 0))
	end

	local Point = self:Project(Position)
	if not Point then
		return
	end

	local Origin, Size = self.RectOrigin, self.RectSize
	local OriginName = Visuals.ESPVisuals_TracerOrigin
	local FromY = OriginName == "Top" and Origin.Y or OriginName == "Center" and Origin.Y + Size.Y * 0.5 or Origin.Y + Size.Y
	local From = Vector2.new(Origin.X + Size.X * 0.5, FromY)
	ImDrawing.Line(From, Point, Visuals.ESPVisuals_TracerColor, Visuals.ESPVisuals_TracerThickness, 1 - Visuals.ESPVisuals_TracerTransparency)
end

function ESPPreviewModule:Update(DeltaTime)
	local Viewport = self.Viewport
	if not Viewport or not Viewport.Parent then
		return
	end

	Viewport.BackgroundColor3 = Library.BackgroundColor
	Viewport.BorderColor3 = Library.OutlineColor

	if not (Library.Toggled and self:IsShown() and Viewport.AbsoluteSize.X > 1) then
		return
	end

	if not self.Model or not self.Model.Parent then
		self:Rebuild()
		if not self.Model then
			return
		end
	end

	self.Angle += DeltaTime * 0.5
	self:Frame()
	local Center, Radius = self.Center, self.Radius
	local Offset = Vector3.new(math.sin(self.Angle) * Radius, Radius * 0.12, math.cos(self.Angle) * Radius)
	self.ViewCamera.CFrame = CFrame.lookAt(Center + Offset, Center)

	self:UpdateChams()

	self.RectOrigin = Viewport.AbsolutePosition + self.GuiService:GetGuiInset()
	self.RectSize = Viewport.AbsoluteSize

	if not Visuals.ESPVisuals_MasterSwitch then
		return
	end

	local Character = LocalPlayer.Character
	local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
	local Health = Humanoid and Humanoid.Health or 100
	local MaxHealth = Humanoid and Humanoid.MaxHealth or 100
	local Ratio = MaxHealth > 0 and math.clamp(Health / MaxHealth, 0, 1) or 0

	local Distance = 0
	local Root = Character and Character:FindFirstChild("HumanoidRootPart")
	if Root then
		Distance = (Root.Position - Camera.CFrame.Position).Magnitude
	end

	local Left, Top, Right, Bottom = self:Bounds()
	if Left then
		if Visuals.ESPVisuals_Boxes then
			self:DrawBox(Left, Top, Right, Bottom)
		end
		if Visuals.ESPVisuals_Healthbars then
			self:DrawHealthbar(Left, Top, Right, Bottom, Ratio)
		end
		if Visuals.ESPVisuals_ElementTags then
			self:DrawTags(Left, Top, Right, Bottom, Health, Distance)
		end
	end

	if Visuals.ESPVisuals_Skeletons then
		self:DrawSkeleton()
	end

	if Visuals.ESPVisuals_Tracers then
		self:DrawTracer()
	end
end

function ESPPreviewModule:Unload()
	if self.Connection then
		self.Connection:Disconnect()
		self.Connection = nil
	end
	if self.Highlight then
		self.Highlight:Destroy()
		self.Highlight = nil
	end
	if self.Model then
		self.Model:Destroy()
		self.Model = nil
	end
	if self.Viewport then
		self.Viewport:Destroy()
		self.Viewport = nil
	end
	self.Parts = nil
end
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

local DamageStackRadius = 6
local DamageRise = 3
local DamageSpawnLift = 0.35
local DamageJitter = 0.6
local DamagePopStart = 1.6
local DamageHeadshotScale = 1.15
local MarkerArm = 5
local MarkerDiagonal = 5
local MarkerPopDuration = 0.18

local HitLogModule = {Entries = {}, Max = 8}

function HitLogModule:Push(Text)
	table.insert(self.Entries, {Text = Text, Started = os.clock()})
	while #self.Entries > self.Max do
		table.remove(self.Entries, 1)
	end
end

function HitLogModule:Draw()
	local Count = #self.Entries
	if Count == 0 then
		return
	end

	local Now = os.clock()
	local Duration = math.max(Visuals.HitLogs_Duration, 0.1)
	local Size = Visuals.HitLogs_Size
	local Step = Size + Visuals.HitLogs_Spacing
	local Viewport = Camera.ViewportSize
	local BaseY = Viewport.Y - Visuals.HitLogs_Offset

	for Index = Count, 1, -1 do
		local Entry = self.Entries[Index]
		local Elapsed = Now - Entry.Started
		if Elapsed >= Duration then
			table.remove(self.Entries, Index)
		else
			local Opacity = 1
			if Elapsed < 0.12 then
				Opacity = Elapsed / 0.12
			elseif Elapsed > Duration - 0.4 then
				Opacity = math.clamp((Duration - Elapsed) / 0.4, 0, 1)
			end

			local Width = Library and Library.GetTextBounds and select(1, Library:GetTextBounds(Entry.Text, Library.Font, Size)) or (#Entry.Text * Size * 0.5)
			local Row = Count - Index
			local Position = Vector2.new(Viewport.X * 0.5 - Width * 0.5, BaseY - Row * Step)

			ImDrawing.Text(Position + Vector2.new(1, 1), Entry.Text, Visuals.HitLogs_OutlineColor, Size, Opacity * 0.85)
			ImDrawing.Text(Position, Entry.Text, Visuals.HitLogs_Color, Size, Opacity)
		end
	end
end

function HitLogModule:Unload()
	table.clear(self.Entries)
end

local HitFXModule = {Numbers = {}, Chams = {}, LastCham = nil}

function HitFXModule:SpawnDamageNumber(Position, Amount, Headshot)
	for Index = #self.Numbers, 1, -1 do
		local Existing = self.Numbers[Index]
		if (Existing.Base - Position).Magnitude <= DamageStackRadius then
			Amount += Existing.Amount
			Headshot = Headshot or Existing.Headshot
			if Existing.Model then
				Existing.Model:Destroy()
			end
			table.remove(self.Numbers, Index)
			break
		end
	end

	local Base = Position + Vector3.new(
		(math.random() - 0.5) * DamageJitter,
		DamageSpawnLift + (math.random() - 0.5) * DamageJitter,
		(math.random() - 0.5) * DamageJitter
	)

	local Anchor = Protected[Instance.new("Part")]
	Anchor.Anchored, Anchor.CanCollide, Anchor.CanQuery, Anchor.CanTouch, Anchor.Transparency = true, false, false, false, 1
	Anchor.Size = Vector3.one * 0.05
	Anchor.Position, Anchor.Parent = Base, workspace

	local Billboard = Protected[Instance.new("BillboardGui")]
	Billboard.AlwaysOnTop, Billboard.LightInfluence = true, 0
	Billboard.Size = UDim2.fromOffset(200, 60)
	Billboard.Adornee, Billboard.Parent = Anchor, Anchor

	local Label = Protected[Instance.new("TextLabel")]
	Label.BackgroundTransparency, Label.BorderSizePixel = 1, 0
	Label.Size = UDim2.fromScale(1, 1)
	Label.Font = Enum.Font.GothamBold
	Label.TextColor3 = Headshot and Visuals.Combat_DamageNumberHeadshotColor or Visuals.Combat_DamageNumberColor
	Label.TextStrokeColor3, Label.TextStrokeTransparency = Visuals.Combat_DamageNumberOutlineColor, 0.55
	Label.TextSize = Visuals.Combat_DamageNumberSize
	Label.Text = string.format("%d", math.floor(Amount + 0.5))
	Label.Parent = Billboard

	table.insert(self.Numbers, {
		Model = Anchor,
		Billboard = Billboard,
		Label = Label,
		Base = Base,
		Amount = Amount,
		Headshot = Headshot,
		Rest = Headshot and DamageHeadshotScale or 1,
		Size = Visuals.Combat_DamageNumberSize,
		Lifetime = Visuals.Combat_DamageNumberLifetime,
		Float = Visuals.Combat_DamageNumberFloat,
		Started = os.clock()
	})
end

function HitFXModule:SpawnHitChams(Entry)
	local Parts = Entry and Entry.Parts
	if type(Parts) ~= "table" then
		return
	end

	if Visuals.Combat_HitChamsLastOnly and self.LastCham then
		if self.LastCham.Model then
			self.LastCham.Model:Destroy()
		end
		for Index = #self.Chams, 1, -1 do
			if self.Chams[Index] == self.LastCham then
				table.remove(self.Chams, Index)
			end
		end
		self.LastCham = nil
	end

	local Shading = Visuals.Combat_HitChamsBehindWalls and Enum.AdornShading.AlwaysOnTop or Enum.AdornShading.Default
	local Color = Visuals.Combat_HitChamsColor

	local Model = Protected[Instance.new("Model")]
	Model.Parent = workspace

	local Head = Entry.Head
	local Adornments = {}
	for _,Part in ipairs(Parts) do
		if typeof(Part) == "Instance" and Part:IsA("BasePart") then
			local Size = Part.Size
			if Size.Magnitude > 0 then
				local Clone = Protected[Instance.new("Part")]
				Clone.Anchored, Clone.CanCollide, Clone.CanQuery, Clone.CanTouch = true, false, false, false
				Clone.Transparency, Clone.Size, Clone.CFrame = 1, Size, Part.CFrame
				Clone.Parent = Model

				local Adorn
				if Part == Head then
					Adorn = Protected[Instance.new("CylinderHandleAdornment")]
					Adorn.Radius = math.max(Size.X, Size.Z) * 0.5
					Adorn.Height = Size.Y
					Adorn.Angle = 360
					Adorn.CFrame = CFrame.Angles(math.rad(90), 0, 0)
				else
					Adorn = Protected[Instance.new("BoxHandleAdornment")]
					Adorn.Size = Size
				end

				Adorn.Adornee, Adorn.Color3, Adorn.Shading, Adorn.ZIndex = Clone, Color, Shading, 1
				Adorn.Transparency = 0
				Adorn.Parent = Model
				table.insert(Adornments, Adorn)
			end
		end
	end

	if #Adornments == 0 then
		Model:Destroy()
		return
	end

	local Effect = {
		Model = Model,
		Adornments = Adornments,
		Lifetime = Visuals.Combat_HitChamsLifetime,
		Fade = Visuals.Combat_HitChamsDisappearing == "Fade",
		Started = os.clock()
	}
	table.insert(self.Chams, Effect)
	self.LastCham = Effect
end

function HitFXModule:Update()
	local Now = os.clock()

	for Index = #self.Numbers, 1, -1 do
		local Effect = self.Numbers[Index]
		local Elapsed = Now - Effect.Started
		if Elapsed >= Effect.Lifetime or not Effect.Model.Parent then
			Effect.Model:Destroy()
			table.remove(self.Numbers, Index)
		else
			local Alpha = Elapsed / Effect.Lifetime

			local Pop = Effect.Rest
			if Elapsed < 0.22 then
				local T = Elapsed / 0.22
				local Eased = 1 - (1 - T) * (1 - T)
				Pop = DamagePopStart + (Effect.Rest - DamagePopStart) * Eased
			end
			Effect.Label.TextSize = math.max(1, Effect.Size * Pop)

			if Effect.Float then
				local Lift = DamageRise * (1 - (1 - Alpha) * (1 - Alpha))
				Effect.Model.Position = Effect.Base + Vector3.new(0, Lift, 0)
			end

			local Fade = Alpha <= 0.55 and 0 or (Alpha - 0.55) / 0.45
			Effect.Label.TextTransparency = Fade
			Effect.Label.TextStrokeTransparency = 0.55 + (1 - 0.55) * Fade
		end
	end

	for Index = #self.Chams, 1, -1 do
		local Effect = self.Chams[Index]
		local Elapsed = Now - Effect.Started
		if Elapsed >= Effect.Lifetime or not Effect.Model.Parent then
			Effect.Model:Destroy()
			if self.LastCham == Effect then
				self.LastCham = nil
			end
			table.remove(self.Chams, Index)
		elseif Effect.Fade then
			local Alpha = Elapsed / Effect.Lifetime
			for _,Adorn in ipairs(Effect.Adornments) do
				Adorn.Transparency = Alpha
			end
		end
	end
end

function HitFXModule:Unload()
	for _,Effect in ipairs(self.Numbers) do
		if Effect.Model then
			Effect.Model:Destroy()
		end
	end
	table.clear(self.Numbers)

	for _,Effect in ipairs(self.Chams) do
		if Effect.Model then
			Effect.Model:Destroy()
		end
	end
	table.clear(self.Chams)
	self.LastCham = nil
end

local FXAssetRoot = "ns__fx/"

local FXAssetsModule = {Beams = {}, HitEffects = {}, Sounds = {}, BeamNames = {}, HitEffectNames = {}, SoundNames = {}, Loaded = false}

function FXAssetsModule:ReadJSON(Path)
	if not (isfile and isfile(Path)) then
		return nil
	end

	local Ok, Raw = pcall(readfile, Path)
	if not Ok or type(Raw) ~= "string" then
		return nil
	end

	local Decoded
	Ok, Decoded = pcall(HttpService.JSONDecode, HttpService, Raw)
	if not Ok or type(Decoded) ~= "table" then
		return nil
	end
	return Decoded
end

function FXAssetsModule:ResolveTexture(Value)
	if type(Value) ~= "string" or Value == "" then
		return nil
	end

	if Value:find("^rbxasset") or Value:find("^http") then
		return Value
	end

	if Value:find("^%d+$") then
		return "rbxassetid://" .. Value
	end

	local Path = FXAssetRoot .. "images/" .. Value
	if isfile and isfile(Path) and getcustomasset then
		local Ok, Asset = pcall(getcustomasset, Path)
		if Ok and type(Asset) == "string" then
			return Asset
		end
	end
	return nil
end

function FXAssetsModule:Load()
	if self.Loaded then
		return
	end
	self.Loaded = true

	if not (listfiles and isfolder) then
		return
	end

	local Folders = {{"beams", self.Beams, self.BeamNames}, {"hiteffects", self.HitEffects, self.HitEffectNames}}
	for _,Spec in ipairs(Folders) do
		local Folder = FXAssetRoot .. Spec[1]
		if isfolder(Folder) then
			local Ok, Files = pcall(listfiles, Folder)
			if Ok and type(Files) == "table" then
				for _,File in ipairs(Files) do
					if type(File) == "string" and File:sub(-5):lower() == ".json" then
						local Manifest = self:ReadJSON(File)
						if Manifest then
							local Name = type(Manifest.name) == "string" and Manifest.name or File:match("([^/\\]+)%.json$")
							if Name then
								Spec[2][Name] = Manifest
								table.insert(Spec[3], Name)
							end
						end
					end
				end
			end
		end
	end

	local SoundFolder = FXAssetRoot .. "hitsounds"
	if isfolder(SoundFolder) then
		local Ok, Files = pcall(listfiles, SoundFolder)
		if Ok and type(Files) == "table" then
			for _,File in ipairs(Files) do
				if type(File) == "string" then
					local Name, Extension = File:match("([^/\\]+)%.([^%.]+)$")
					if Name and Extension then
						Extension = Extension:lower()
						if Extension == "wav" or Extension == "mp3" or Extension == "ogg" then
							self.Sounds[Name] = File
							table.insert(self.SoundNames, Name)
						end
					end
				end
			end
		end
	end

	table.sort(self.BeamNames)
	table.sort(self.HitEffectNames)
	table.sort(self.SoundNames)
end

function FXAssetsModule:PlayHitSound(Name)
	self:Load()

	local Path = self.Sounds[Name]
	if not Path or not getcustomasset then
		return false
	end

	local Ok, Asset = pcall(getcustomasset, Path)
	if not Ok or type(Asset) ~= "string" then
		return false
	end

	local Sound = Protected[Instance.new("Sound")]
	Sound.SoundId = Asset
	Sound.Volume = math.clamp(Visuals.Combat_HitSoundVolume, 0, 10)
	Sound.Parent = CoreGui
	Sound:Play()

	Sound.Ended:Once(function()
		Sound:Destroy()
	end)
	Debris:AddItem(Sound, 10)
	return true
end

local function ns__BuildNumberSequence(Keypoints, Fallback, Scale)
	Scale = Scale or 1
	if type(Keypoints) ~= "table" or #Keypoints == 0 then
		return NumberSequence.new(Fallback * Scale)
	end

	local Points = {}
	for _,Point in ipairs(Keypoints) do
		if type(Point) == "table" then
			local Time = tonumber(Point[1]) or 0
			local Value = tonumber(Point[2]) or 0
			table.insert(Points, NumberSequenceKeypoint.new(math.clamp(Time, 0, 1), Value * Scale))
		end
	end

	if #Points < 2 then
		return NumberSequence.new(Fallback * Scale)
	end

	table.sort(Points, function(Left, Right)
		return Left.Time < Right.Time
	end)
	return NumberSequence.new(Points)
end

local function ns__BuildColorSequence(Keypoints)
	if type(Keypoints) ~= "table" or #Keypoints < 2 then
		return nil
	end

	local Points = {}
	for _,Point in ipairs(Keypoints) do
		if type(Point) == "table" then
			local Time = tonumber(Point[1]) or 0
			local R = tonumber(Point[2]) or 0
			local G = tonumber(Point[3]) or 0
			local B = tonumber(Point[4]) or 0
			table.insert(Points, ColorSequenceKeypoint.new(math.clamp(Time, 0, 1), Color3.new(R, G, B)))
		end
	end

	if #Points < 2 then
		return nil
	end

	table.sort(Points, function(Left, Right)
		return Left.Time < Right.Time
	end)
	return ColorSequence.new(Points)
end

local function ns__BuildNumberRange(Range, Fallback)
	if type(Range) ~= "table" then
		return NumberRange.new(Fallback)
	end

	local Min = tonumber(Range[1]) or Fallback
	local Max = tonumber(Range[2]) or Min
	if Max < Min then
		Min, Max = Max, Min
	end
	return NumberRange.new(Min, Max)
end

local function ns__EnumOrNil(EnumType, Name)
	if type(Name) ~= "string" then
		return nil
	end

	for _,Item in ipairs(EnumType:GetEnumItems()) do
		if Item.Name == Name then
			return Item
		end
	end
	return nil
end

local function ns__ApplyParticle(Emitter, Spec, Color, Scale)
	local Texture = FXAssetsModule:ResolveTexture(Spec.texture)
	if Texture then
		Emitter.Texture = Texture
	end

	Emitter.Color = Color or ns__BuildColorSequence(Spec.color) or ColorSequence.new(Color3.new(1, 1, 1))
	Emitter.Transparency = ns__BuildNumberSequence(Spec.transparency, 0)
	Emitter.Size = ns__BuildNumberSequence(Spec.size, 1, Scale)

	if Spec.squash then
		Emitter.Squash = ns__BuildNumberSequence(Spec.squash, 0)
	end

	Emitter.Lifetime = ns__BuildNumberRange(Spec.lifetime, 1)
	Emitter.Speed = ns__BuildNumberRange(Spec.speed, 5)
	Emitter.RotSpeed = ns__BuildNumberRange(Spec.rotSpeed, 0)
	Emitter.Rotation = ns__BuildNumberRange(Spec.rotation, 0)

	if type(Spec.spreadAngle) == "table" then
		Emitter.SpreadAngle = Vector2.new(tonumber(Spec.spreadAngle[1]) or 0, tonumber(Spec.spreadAngle[2]) or 0)
	end

	if type(Spec.acceleration) == "table" then
		Emitter.Acceleration = Vector3.new(tonumber(Spec.acceleration[1]) or 0, tonumber(Spec.acceleration[2]) or 0, tonumber(Spec.acceleration[3]) or 0)
	end

	local Numbers = {
		{"brightness", "Brightness"}, {"lightEmission", "LightEmission"}, {"lightInfluence", "LightInfluence"},
		{"drag", "Drag"}, {"zOffset", "ZOffset"}, {"timeScale", "TimeScale"}, {"velocityInheritance", "VelocityInheritance"}
	}
	for _,Pair in ipairs(Numbers) do
		if type(Spec[Pair[1]]) == "number" then
			Emitter[Pair[2]] = Spec[Pair[1]]
		end
	end

	if type(Spec.lockedToPart) == "boolean" then
		Emitter.LockedToPart = Spec.lockedToPart
	end

	local Enums = {
		{Enum.ParticleEmitterShape, "shape", "Shape"},
		{Enum.ParticleOrientation, "orientation", "Orientation"},
		{Enum.NormalId, "emissionDirection", "EmissionDirection"},
		{Enum.ParticleFlipbookLayout, "flipbookLayout", "FlipbookLayout"},
		{Enum.ParticleFlipbookMode, "flipbookMode", "FlipbookMode"}
	}
	for _,Entry in ipairs(Enums) do
		local Item = ns__EnumOrNil(Entry[1], Spec[Entry[2]])
		if Item then
			Emitter[Entry[3]] = Item
		end
	end

	if type(Spec.flipbookFramerate) == "table" then
		Emitter.FlipbookFramerate = ns__BuildNumberRange(Spec.flipbookFramerate, 1)
	end

	if type(Spec.flipbookStartRandom) == "boolean" then
		Emitter.FlipbookStartRandom = Spec.flipbookStartRandom
	end

	if type(Spec.flipbookBlendFrames) == "boolean" then
		Emitter.FlipbookBlendFrames = Spec.flipbookBlendFrames
	end

	Emitter.Rate = 0
	Emitter.Enabled = false
end

local function ns__SpawnHitEffect(Position, ManifestName)
	FXAssetsModule:Load()

	local Manifest = FXAssetsModule.HitEffects[ManifestName]
	if not Manifest or type(Manifest.particles) ~= "table" or #Manifest.particles == 0 then
		return false
	end

	local Anchor = Protected[Instance.new("Part")]
	Anchor.Anchored, Anchor.CanCollide, Anchor.CanQuery, Anchor.CanTouch, Anchor.Transparency = true, false, false, false, 1
	Anchor.Size = Vector3.one * 0.05
	Anchor.Position, Anchor.Parent = Position, workspace

	local Color = Visuals.Combat_KillEffectUseColor and ColorSequence.new(Visuals.Combat_KillEffectColor) or nil
	local Scale = math.clamp(Visuals.Combat_KillEffectScale, 0.1, 5)
	local Multiplier = math.clamp(Visuals.Combat_KillEffectAmount, 0.1, 5)
	local Longest = 0

	for _,Spec in ipairs(Manifest.particles) do
		if type(Spec) == "table" then
			local Emitter = Protected[Instance.new("ParticleEmitter")]
			ns__ApplyParticle(Emitter, Spec, Color, Scale)
			Emitter.Parent = Anchor

			local Count = math.max(1, math.floor((tonumber(Spec.emitCount) or 30) * Multiplier))
			Emitter:Emit(Count)

			local Life = Emitter.Lifetime.Max
			if Life > Longest then
				Longest = Life
			end
		end
	end

	Debris:AddItem(Anchor, Longest + 0.5)
	return true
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
			if Entry and (Visuals.Combat_HitMarkers or Visuals.Combat_HitParticles or Visuals.Combat_KillEffect or Visuals.Combat_PulseMarker or Visuals.Combat_DamageNumbers or Visuals.Combat_HitChams or Visuals.Combat_HitSound or Visuals.HitLogs_Enabled) then
				local Part = Args and Args.Headshot and Entry.Head or Entry.Body or Entry.Root or Entry.Head
				if Part then
					table.insert(FXModule.Queue, {Kind = "Hit", Name = Entry.Model.Name, Damage = Damage, Part = Args and Args.Headshot and "Head" or "Body", Position = Part.Position, Headshot = (Args and Args.Headshot) and true or false, Lethal = (tonumber(Victim.Health) or 1) <= 0, Damage = Damage, Entry = Entry})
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

				local Style = Visuals[Prefix .. "TracerType"]
				local Opacity = Visuals[Prefix .. "TracerAlpha"]
				local TracerColor = Visuals[Prefix .. "TracerColor"]
				local FadeMode = Visuals[Prefix .. "TracerFadeMode"]
				local Duration = Visuals[Prefix .. "TracerDuration"]
				local Thickness = Visuals[Prefix .. "TracerThickness"]

				FXAssetsModule:Load()
				local StyleName = Style:match("^Styled: (.+)$")
				local Manifest = StyleName and FXAssetsModule.Beams[StyleName]

				if Style == "Adornment" then
					local Offset = Event.To - Event.From
					local Length = Offset.Magnitude
					if Length < 0.01 then
						Anchor:Destroy()
					else
						Anchor.CFrame = CFrame.lookAt(Event.From + Offset * 0.5, Event.To)

						local Girth = Thickness * 0.02
						local Adorn = Protected[Instance.new("BoxHandleAdornment")]
						Adorn.Adornee, Adorn.AlwaysOnTop, Adorn.ZIndex = Anchor, true, 0
						Adorn.Color3 = Color3.new(math.min(TracerColor.R * 10, 1), math.min(TracerColor.G * 10, 1), math.min(TracerColor.B * 10, 1))
						Adorn.Transparency = 1 - Opacity
						Adorn.Size = Vector3.new(Girth, Girth, Length)
						Adorn.Parent = Anchor

						table.insert(Effects, {Kind = "Adorn", Model = Anchor, Adorn = Adorn, Width = Girth, Length = Length, Opacity = Opacity, FadeMode = FadeMode, Duration = Duration, Started = os.clock()})
					end
				else
					local From, To = Protected[Instance.new("Attachment")], Protected[Instance.new("Attachment")]
					From.Position, To.Position = Event.From, Event.To
					From.Parent, To.Parent = Anchor, Anchor

					local Beam = Protected[Instance.new("Beam")]
					Beam.Attachment0, Beam.Attachment1, Beam.FaceCamera = From, To, true
					Beam.TextureMode, Beam.TextureLength, Beam.LightEmission = Enum.TextureMode.Wrap, 30, 1

					local Wavy = Style == "Wavy Beam"
					local Width = Thickness * (Wavy and 1 or 0.05)
					local Width1 = Width
					Beam.Texture = Wavy and "rbxassetid://446111271" or ""

					if Manifest then
						local Texture = FXAssetsModule:ResolveTexture(Manifest.texture)
						if Texture then
							Beam.Texture = Texture
						end

						local Mode = ns__EnumOrNil(Enum.TextureMode, Manifest.textureMode)
						if Mode then
							Beam.TextureMode = Mode
						end

						local Scalars = {
							{"textureLength", "TextureLength"}, {"textureSpeed", "TextureSpeed"},
							{"lightEmission", "LightEmission"}, {"lightInfluence", "LightInfluence"},
							{"curveSize0", "CurveSize0"}, {"curveSize1", "CurveSize1"}, {"zOffset", "ZOffset"}
						}
						for _,Pair in ipairs(Scalars) do
							if type(Manifest[Pair[1]]) == "number" then
								Beam[Pair[2]] = Manifest[Pair[1]]
							end
						end

						if type(Manifest.faceCamera) == "boolean" then
							Beam.FaceCamera = Manifest.faceCamera
						end

						local Base = Thickness * 0.2
						Width = (tonumber(Manifest.width0) or 0.25) * Base
						Width1 = (tonumber(Manifest.width1) or 0.55) * Base
					end

					Beam.Width0, Beam.Width1 = Width, Width1
					Beam.Color, Beam.Transparency = ColorSequence.new(TracerColor), NumberSequence.new(1 - Opacity)
					Beam.Parent = Anchor
					table.insert(Effects, {Kind = "Tracer", Model = Anchor, Beam = Beam, Width = Width, Width1 = Width1, Opacity = Opacity, Pop = true, FadeMode = FadeMode, Duration = Duration, Started = os.clock()})
				end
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

				if Visuals.HitLogs_Position == "Bottom Center" then
					HitLogModule:Push(Text)
				else
					table.insert(self.NotifyQueue, Text)
				end
			end

			if Visuals.Combat_HitMarkers then
				table.insert(Effects, {Kind = "Marker", Position = Event.Position, Duration = Visuals.Combat_HitMarkerDuration, Started = os.clock()})
			end

			if Visuals.Combat_HitSound then
				local Choice = Event.Lethal and Visuals.Combat_HitSoundKill or Event.Headshot and Visuals.Combat_HitSoundHeadshot or Visuals.Combat_HitSoundHit
				if Choice and Choice ~= "None" then
					FXAssetsModule:PlayHitSound(Choice)
				end
			end

			if Visuals.Combat_PulseMarker then
				table.insert(Effects, {Kind = "Pulse", Headshot = Event.Headshot, Duration = Visuals.Combat_PulseMarkerDuration, Started = os.clock()})
			end

			if Visuals.Combat_DamageNumbers then
				HitFXModule:SpawnDamageNumber(Event.Position, tonumber(Event.Damage) or 0, Event.Headshot)
			end

			if Visuals.Combat_HitChams then
				HitFXModule:SpawnHitChams(Event.Entry)
			end

			if Visuals.Combat_KillEffect then
				local Choice = Event.Lethal and Visuals.Combat_KillEffectKill or Event.Headshot and Visuals.Combat_KillEffectHeadshot or Visuals.Combat_KillEffectHit
				if Choice and Choice ~= "None" then
					ns__SpawnHitEffect(Event.Position, Choice)
				end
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
			local Pop = 1
			if Effect.Pop and Elapsed < 0.08 then
				local T = Elapsed / 0.08
				local Eased = T * T * (3 - 2 * T)
				Pop = 1.7 + (1 - 1.7) * Eased
			end

			if Effect.FadeMode == "Width" then
				local Scale = Pop * (1 - Alpha)
				Effect.Beam.Width0, Effect.Beam.Width1 = Effect.Width * Scale, (Effect.Width1 or Effect.Width) * Scale
			else
				Effect.Beam.Width0, Effect.Beam.Width1 = Effect.Width * Pop, (Effect.Width1 or Effect.Width) * Pop
				Effect.Beam.Transparency = NumberSequence.new(1 - Effect.Opacity * (1 - Alpha))
			end
		elseif Effect.Kind == "Adorn" then
			if Effect.FadeMode == "Width" then
				local Girth = Effect.Width * (1 - Alpha)
				Effect.Adorn.Size = Vector3.new(Girth, Girth, Effect.Length)
			else
				Effect.Adorn.Transparency = 1 - Effect.Opacity * (1 - Alpha)
			end
		elseif Effect.Kind == "Pulse" then
			local Scale
			if Elapsed < MarkerPopDuration then
				local T = Elapsed / MarkerPopDuration
				Scale = 1 - 0.68 * math.exp(-5.5 * T) * math.cos(7.5 * T)
			else
				local T = math.min((Elapsed - MarkerPopDuration) / math.max(Effect.Duration - MarkerPopDuration, 0.01), 1)
				local Eased = T * T * (3 - 2 * T)
				Scale = 1 + (1.52 - 1) * Eased
			end

			local Opacity = 1
			if Elapsed > MarkerPopDuration then
				local T = (Elapsed - MarkerPopDuration) / math.max(Effect.Duration - MarkerPopDuration, 0.01)
				Opacity = math.clamp(1 - T * T * (3 - 2 * T), 0, 1)
			end

			if Opacity > 0 then
				local Center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
				local Color = Effect.Headshot and Visuals.Combat_PulseMarkerHeadshotColor or Visuals.Combat_PulseMarkerHitColor
				local Thickness = Visuals.Combat_PulseMarkerThickness
				local Outline = Visuals.Combat_PulseMarkerOutlineColor
				local Reach = MarkerDiagonal * Scale
				local Arm = MarkerArm * Scale * 0.5

				for X = -1, 1, 2 do
					for Y = -1, 1, 2 do
						local Axis = Vector2.new(X, Y).Unit
						local Mid = Center + Vector2.new(X, Y) * Reach
						local From, To = Mid - Axis * Arm, Mid + Axis * Arm
						ImDrawing.Line(From, To, Outline, Thickness + 2, Opacity)
						ImDrawing.Line(From, To, Color, Thickness, Opacity)
					end
				end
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
	if self.FiringThread then
		local Status = coroutine.status(self.FiringThread)
		if Status == "dead" then
			self.FiringThread = nil
		elseif self.FiringStarted and os.clock() - self.FiringStarted > 1 then
			self.FiringThread = nil
		else
			return
		end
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

	self.FiringStarted = os.clock()
	self.FiringThread = coroutine.create(function()
		Component:LocalShoot()
		self.FiringThread = nil
		self.FiringStarted = nil
	end)
	task.spawn(self.FiringThread)
end

function TriggerBotModule:Stop()
	local OwnedComponent = self.OwnedComponent
	if OwnedComponent then
		OwnedComponent:StopShootingTimer({Input = self.Input})
		self.OwnedComponent = nil
	end

	if self.FiringThread and coroutine.status(self.FiringThread) ~= "running" then
		self.FiringThread = nil
		self.FiringStarted = nil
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
		Shot.Position = PlayersModule:Extrapolate(Shot.Entry, Shot.Position, Origin)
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

		if Aiming.RageBot_Backtrack and Shot.Entry and Shot.Position then
			local Rewound, RewoundTime = PlayersModule:SelectBacktrack(Shot.Entry, Shot.Origin, Shot.Position)
			if Rewound and RewoundTime then
				local BacktrackDelta = Rewound - Shot.Origin
				if BacktrackDelta.Magnitude > 0 then
					Shot.Position = Rewound
					Shot.Direction = BacktrackDelta.Unit
					Args.ReplicateTime = RewoundTime
				end
			end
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
	WorldTabModule:Init()
	UIBackdropModule:Init()

	Library:BuildUI({Aiming, Visuals, Miscellaneous}, {function()
		VisibilityModule:CacheMultiPoint()
	end, function(Flag)
		SoundModule:Play(Flag)
	end}, (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()))

	ESPPreviewModule:Init()
	UIFontModule:CenterTitle()

	Shared.ns__SetUIFont = function(Value)
		UIFontModule:Apply(Value)
		UIFontModule:CenterTitle()
	end

	local FontOption = Library.Options and Library.Options.UIFont
	if FontOption and FontOption.Value and FontOption.Value ~= "Default" then
		UIFontModule:Apply(FontOption.Value)
		UIFontModule:CenterTitle()
	end

	Shared.ns__WorldTabUnload = function()
		WorldTabModule:Unload()
		UIBackdropModule:Unload()
		ESPPreviewModule:Unload()
		HitFXModule:Unload()
		HitLogModule:Unload()
	end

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
		PlayersModule:RecordHistory()
		PlayersModule:UpdatePrediction()

		WorldModule:Update()
		ViewModelModule:Update()
		WorldTabModule:Update()
		UIBackdropModule:Update()
		WeaponModsModule:Update()
		VisibilityModule:Update()

		PlayersModule.Target = Aiming.Aimbot_Enabled and Aiming.Aimbot_Type ~= "None" and PlayersModule:GetTarget()
		PlayersModule.RageTarget = Aiming.RageBot_Enabled and PlayersModule:GetTarget(true)

		ImDrawing.NewFrame()
		AimbotModule:Update(DeltaTime)
		ESPModule:Update()
		ESPPreviewModule:Update(DeltaTime)
		HitFXModule:Update()
		FXModule:Update()
		HitLogModule:Draw()
		ImDrawing.EndFrame()

		TriggerBotModule:Update()
		KnifeAuraModule:Update()
	end)
end)
