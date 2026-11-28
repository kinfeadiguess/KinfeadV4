local vape = shared.knifead
local loadstring = function(...)
	local res, err = loadstring(...)
	if err and vape then
		vape:CreateNotification('KnifeadV4', 'KnifeadV4 error: '..err, 30, 'alert')
	end
	return res
end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local function downloadFile(path, func)
	if not isfile(path) then
		local suc, res = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/kinfeadiguess/KnifeadV4/master/'..select(1, path:gsub('knifead/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--KnifeadV4 cache marker.\n'..res
		end
		pcall(writefile, path, res)
		return (func or function(x) return x end)(res)
	end
	return (func or readfile)(path)
end

vape.Place = 115875349872417
if isfile('knifead/games/'..vape.Place..'.lua') then
	loadstring(readfile('knifead/games/'..vape.Place..'.lua'), 'redliner')(...)
else
	if not shared.KnifeadDev then
		local success, result = pcall(downloadFile, 'knifead/games/'..vape.Place..'.lua')
		if success and result then
			loadstring(result, 'redliner')(...)
		end
	end
end