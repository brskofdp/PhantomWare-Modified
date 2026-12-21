repeat task.wait(0.5) until game:IsLoaded()
if workspace.DistributedGameTime < 3 then
    task.wait(3 - workspace.DistributedGameTime)
end

local Shared = getgenv and getgenv() or _G
if Shared.ns__PhantomWare__Modules then
	return
end

local Base = "NikoletoScripts/PhantomWare/SniperArena/"
for _,Path in ipairs({"NikoletoScripts", "NikoletoScripts/PhantomWare", string.sub(Base, 1, -2), Base .. "Sounds", Base .. "Configs", Base .. "Cache"}) do
    if not isfolder(Path) then
        makefolder(Path)
    end
end

local Players = game:GetService("Players")
repeat task.wait(0.375) until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer

local Success, Modules = pcall(function()
    local ReplicatedStorage, Loaded, Missing = game:GetService("ReplicatedStorage"), {}, {}
    for _,Entry in ipairs({
        {"Weapon", "Client/WeaponController/Weapon", {"PlaySoundOn", "GetSound", "CanPlaySound"}},
        {"EntityService", "Remote/EntityService", {"GetLocalEntity", "FetchEntity", "GetEntity", "Entity"}},
        {"Camera", "Client/CameraController", {"GetCombatOrigin", "GetCombatOriginFn", "GetTargetingEntity"}},
        {"Combat", "Remote/CombatService", {"GetCurrentWeapon", "InvokeAction", "GetWeapons"}},
        {"Game", "Remote/GameService", {"GameClient", "LocalGameClient", "IsGaming", "IsJoined"}},
        {"Components", "Common/CombatService/Components", {"Shootable", "Meleeable", "Consume", "Timer", "Trajectory"}},
        {"Config", "Config/Config", {"Combat", "TeamCollision", "Feature", "GameId"}},
        {"Constant", "Constant", {"ModelType", "CollisionGroup", "GameMode", "WeaponType", "InputAction"}},
        {"Settings", "Client/Settings", {"SetForceCameraMode", "GetCameraModeSetting", "IsFirstPersonCamera", "FirstPersonChanged"}},
        {"VisualComponents", "Client/WeaponController/Components", {"Shootable", "Bullet", "AmmoModel", "Meleeable"}},
        {"NetworkHelper", "Common/NetworkHelper", {"Namespace", "Packets", "Compress", "Decompress"}},
        {"Replicate", "Remote/ReplicateService", {"PauseReplication", "GetReplicateTime", "SetAnchored", "GetVelocity"}},
        {"FakeArm", "Client/FakeArmController/FakeArm", {"OnRender", "GetRenders", "SetCurrentVisible", "OnWeaponControllerActivated"}},
        {"Bobbing", "Client/FakeArmController/Render/Bobbing", {"Render", "Reset"}},
        {"Sway", "Client/FakeArmController/Render/Sway", {"Render", "Reset", "SetInAir", "SetAiming"}},
        {"ArmAim", "Client/FakeArmController/Render/Aim", {"SetArmAim", "Render", "Reset"}},
    }) do
        local Name, Path = Entry[1], Entry[2]
        local Success, Module = pcall(function()
            local Module = ReplicatedStorage
            for Part in string.gmatch(Path, "[^/]+") do
                Module = Module and Module:FindFirstChild(Part)
            end

            if not Module then
                error("Module not found: " .. Path)
            end

            return require(Module)
        end)

        if Success then
            Loaded[Name] = Module
        else
            Missing[#Missing + 1] = Entry
        end
    end

    if #Missing == 0 then
        return Loaded
    end

    assert(getgc or get_gc)

    for _,Object in next, (getgc or get_gc)(true) do
        if type(Object) == "table" then
            for _,Entry in ipairs(Missing) do
                local Name, Module = Entry[1], Object

                if type(Module) == "table" then
                    for _,Value in ipairs(Entry[3]) do
                        if not rawget(Module, Value) then
                            Module = nil
                            break
                        end
                    end

                    if Module then
                        Loaded[Name] = Loaded[Name] or Module
                    end
                end
            end
        end
    end

    for _,Entry in ipairs(Missing) do
        assert(Loaded[Entry[1]], "Module not found: " .. Entry[1])
    end

    return Loaded
end)

if not Success then
    return LocalPlayer:Kick("Exploit not supported.\nReason: " .. tostring(Modules))
end

Shared.ns__PhantomWare__Modules = Modules
loadstring(game:HttpGet("https://raw.githubusercontent.com/nikoladhima/PhantomWare/refs/heads/main/src/SniperArena/src/Main.luau"))()
