-- KnifeadV4 Debug Loader
warn("DEBUG: start")

local isfile = isfile or function(file)
	local suc, res = pcall(function() return readfile(file) end)
	return suc and res ~= nil and res ~= ''
end
local delfile = delfile or function(file) writefile(file, '') end

warn("DEBUG: functions defined")

local BRANCH = 'master'
local BASE_URL = 'https://raw.githubusercontent.com/kinfeadiguess/kinfeadv4/'..BRANCH..'/'

for _, folder in {'knifead', 'knifead/games', 'knifead/profiles', 'knifead/assets', 'knifead/libraries', 'knifead/guis'} do
	if not isfolder(folder) then
		warn("DEBUG: making folder "..folder)
		makefolder(folder)
		warn("DEBUG: made folder "..folder)
	end
end

warn("DEBUG: folders done")

warn("DEBUG: fetching main.lua from github...")
local ok, res = pcall(function()
	return game:HttpGet(BASE_URL..'main.lua', true)
end)
warn("DEBUG: HttpGet done, ok="..tostring(ok).." len="..(ok and #res or 0))

if not ok or res == '404: Not Found' then
	warn("DEBUG: FAILED - "..tostring(res))
	return
end

warn("DEBUG: running loadstring on main.lua...")
local fn, err = loadstring('--KnifeadV4 cache marker.\n'..res, 'main')
if not fn then warn("DEBUG: loadstring fail: "..tostring(err)) return end
warn("DEBUG: main loaded OK, executing...")
pcall(writefile, 'knifead/main.lua', '--KnifeadV4 cache marker.\n'..res)
local ok2, e2 = pcall(fn)
if not ok2 then warn("DEBUG: main exec error: "..tostring(e2)) end
