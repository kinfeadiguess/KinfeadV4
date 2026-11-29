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
local BASE_URL = 'https://raw.githubusercontent.com/kinfeadiguess/kinfeadv4/'..BRANCH..'/'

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
			return game:HttpGet(BASE_URL..select(1, path:gsub('knifead/', '')), true)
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

local function wipeFolder(path)
	if not isfolder(path) then return end
	for _, file in listfiles(path) do
		if file:find('loader') then continue end
		if isfile(file) and select(1, readfile(file):find('--KnifeadV4 cache marker v2.')) == 1 then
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

-- Force re-download if version changed (clears stale cached scripts)
local KNIFEAD_VERSION = '1.0.6'
if not isfile('knifead/profiles/version.txt') or readfile('knifead/profiles/version.txt') ~= KNIFEAD_VERSION then
	for _, f in {'knifead/main.lua', 'knifead/guis/new.lua', 'knifead/games/universal.lua', 'knifead/games/6872265039.lua'} do
		pcall(writefile, f, '')
	end
	writefile('knifead/profiles/version.txt', KNIFEAD_VERSION)
end

return loadstring(downloadFile('knifead/main.lua'), 'main')()
