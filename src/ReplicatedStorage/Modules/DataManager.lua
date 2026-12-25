--!strict
local DataStoreService = game:GetService("DataStoreService")
local playerStore = DataStoreService:GetDataStore("PlayerData_v1")

local DataManager = {}

export type PlayerData = {
	Coins: number,
}

local DEFAULT_DATA: PlayerData = {
	Coins = 0,
}

function DataManager.loadData(player: Player): PlayerData
	local success, result = pcall(function()
		return playerStore:GetAsync("Player_" .. player.UserId)
	end)

	if success and typeof(result) == "table" then
		return { Coins = tonumber(result.Coins) or 0 }
	end

	if not success then
		warn("[DataManager] Load failed: " .. tostring(result))
	end

	return table.clone(DEFAULT_DATA)
end

function DataManager.saveData(player: Player, data: PlayerData): boolean
	local success, err = pcall(function()
		playerStore:SetAsync("Player_" .. player.UserId, data)
	end)
	return success
end

return DataManager
