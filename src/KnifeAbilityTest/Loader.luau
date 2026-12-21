repeat task.wait() until game:IsLoaded()
if workspace.DistributedGameTime < 2.9 then
	task.wait(2.9 - workspace.DistributedGameTime)
end

local OldFolder, Folder = "NikoletoScripts/KAT.lol/", "NikoletoScripts/PhantomWare/KnifeAbilityTest/"
for _,Path in ipairs({"NikoletoScripts", "NikoletoScripts/PhantomWare", Folder, Folder .. "Settings", Folder .. "Themes", Folder .. "Cache"}) do
	if not isfolder(Path) then
		makefolder(Path)
	end
end

if isfolder(OldFolder) then
	for _,Name in {"Cache", "Settings", "Themes"} do
		if isfolder(OldFolder .. Name) then
            for _,File in listfiles(OldFolder .. Name) do
                if isfile(File) then
                    writefile(Folder .. Name .. "/" .. string.match(File, "[^/\\]+$"), readfile(File))
                end
            end
			delfolder(OldFolder .. Name)
		end
	end
	delfolder(OldFolder)
end

local function LoadScript(Path, CurrentFileName, ...)
	local Success, Result = xpcall(function(...)
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/nikoladhima/PhantomWare/refs/heads/main/src/KnifeAbilityTest/" .. Path), Path)(...)
	end, function(Error)
		return debug.traceback("LoadScript Error: " .. tostring(Error), 2)
	end, ...)

	if not Success then
		error(Result, 0)
	end

	if type(Result) == "table" and Result["Failed"] then
		error("[PhantomWare/KnifeAbilityTest/" .. CurrentFileName .. " | ERROR] Failed to load " .. Path .. ", Result: " .. tostring(Result["Value"]), 2)
	end

	return Result
end

local Result = LoadScript("src/Init.luau", "Loader.luau", {
	["Start"] = tick(),
	["LoadScript"] = LoadScript
})

if type(Result) == "table" and Result["Failed"] then
    error("[PhantomWare/KnifeAbilityTest] Fatal load error:\n" .. tostring(Result["Value"]), 0)
end
