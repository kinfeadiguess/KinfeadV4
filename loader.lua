-- KnifeadV4 Loader
-- Rebranded from VapeV4 | Local-first, no auto-update

local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local delfile = delfile or function(file)
	writefile(file, '')
end

local BRANCH = 'master'
local BASE_URL = 'https://raw.githubusercontent.com/kinfeadiguess/KnifeadV4/'..BRANCH..'/'

local function downloadFile(path, func)
	if not isfile(path) then
		local suc, res = pcall(function()
			return game:HttpGet(BASE_URL..select(1, path:gsub('knifead/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--KnifeadV4 cache marker.\n'..res
		end
		writefile(path, res)
	end
	return (func or readfile)(path)
end

local function wipeFolder(path)
	if not isfolder(path) then return end
	for _, file in listfiles(path) do
		if file:find('loader') then continue end
		if isfile(file) and select(1, readfile(file):find('--KnifeadV4 cache marker.')) == 1 then
			delfile(file)
		end
	end
end

for _, folder in {'knifead', 'knifead/games', 'knifead/profiles', 'knifead/assets', 'knifead/libraries', 'knifead/guis'} do
	if not isfolder(folder) then
		makefolder(folder)
	end
end

if not shared.KnifeadDev then
	-- No auto-update check; always use cached files or fetch fresh
	if not isfile('knifead/profiles/commit.txt') then
		writefile('knifead/profiles/commit.txt', BRANCH)
	end
end

writefile('knifead/profiles/asset.txt', '1')

return loadstring(downloadFile('knifead/main.lua'), 'main')()
