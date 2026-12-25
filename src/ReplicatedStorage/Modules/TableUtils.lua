--!strict
local TableUtils = {}

function TableUtils.deepCopy(original: {[any]: any}): {[any]: any}
	local copy = {}
	for key, value in pairs(original) do
		if typeof(value) == "table" then
			copy[key] = TableUtils.deepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

function TableUtils.shuffle(tbl: {any}): {any}
	for i = #tbl, 2, -1 do
		local j = math.random(i)
		tbl[i], tbl[j] = tbl[j], tbl[i]
	end
	return tbl
end

return TableUtils
