repeat task.wait() until game:IsLoaded()
if shared.knifead then shared.knifead:Uninject() end

local vape
local loadstring = function(...)
	local res, err = loadstring(...)
	if err and vape then
		vape:CreateNotification('KnifeadV4', 'KnifeadV4 error: '..err, 30, 'alert')
	end
	return res
end
local queue_on_teleport = queue_on_teleport or function() end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local cloneref = cloneref or function(obj)
	return obj
end
local playersService = cloneref(game:GetService('Players'))

local function downloadFile(path, func)
	local cached = nil
	if isfile(path) then
		local ok, content = pcall(readfile, path)
		if ok and content and content:find('--KnifeadV4 cache marker v2', 1, true) then
			cached = content
		end
	end
	if not cached then
		local suc, res = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/kinfeadiguess/kinfeadv4/master/'..select(1, path:gsub('knifead/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--KnifeadV4 cache marker v2.\n'..res
		end
		pcall(writefile, path, res)
		return (func or function(x) return x end)(res)
	end
	return (func or function(x) return x end)(cached)
end

local function finishLoading()
	vape.Init = nil
	vape:Load()
	task.spawn(function()
		repeat
			vape:Save()
			task.wait(10)
		until not vape.Loaded
	end)

	local teleportedServers
	vape:Clean(playersService.LocalPlayer.OnTeleport:Connect(function()
		if (not teleportedServers) and (not shared.KnifeadIndependent) then
			teleportedServers = true
			local teleportScript = [[
				shared.knifeadreload = true
				if shared.KnifeadDev then
					loadstring(readfile('knifead/loader.lua'), 'loader')()
				else
					loadstring(game:HttpGet('https://raw.githubusercontent.com/kinfeadiguess/kinfeadv4/master/loader.lua', true), 'loader')()
				end
			]]

			if shared.KnifeadDev then
				teleportScript = 'shared.KnifeadDev = true\n'..teleportScript
			end

			if shared.KnifeadCustomProfile then
				teleportScript = 'shared.KnifeadCustomProfile = "'..shared.KnifeadCustomProfile..'"\n'..teleportScript
			end

			vape:Save()
			queue_on_teleport(teleportScript)
		end
	end))

	if not shared.knifeadreload then
		if not vape.Categories then return end
		if vape.Settings.GUI.Options['GUI bind indicator'].Enabled then
			vape:CreateNotification('KnifeadV4 Loaded', vape.KnifeadButton and 'Press the button to open KnifeadV4' or 'Press '..table.concat(vape.GUIBind.Keys, ' + '):upper()..' to open GUI', 5)
		end
	end
end

if not isfile('knifead/profiles/gui.txt') then
	writefile('knifead/profiles/gui.txt', 'new')
end
local gui = 'new'--readfile('knifead/profiles/gui.txt')

if not isfolder('knifead/assets/'..gui) then
	makefolder('knifead/assets/'..gui)
end
vape = loadstring(downloadFile('knifead/guis/'..gui..'.lua'), 'gui')()
shared.knifead = vape

if not shared.KnifeadIndependent then
	loadstring(downloadFile('knifead/games/universal.lua'), 'universal')()
	if isfile('knifead/games/'..game.PlaceId..'.lua') then
		loadstring(readfile('knifead/games/'..game.PlaceId..'.lua'), tostring(game.PlaceId))(...)
	else
		if not shared.KnifeadDev then
			local success, data = pcall(downloadFile, 'knifead/games/'..game.PlaceId..'.lua')
			if success then
				loadstring(data, tostring(game.PlaceId))(...)
			end
		end
	end
	finishLoading()
else
	vape.Init = finishLoading
	return vape
end