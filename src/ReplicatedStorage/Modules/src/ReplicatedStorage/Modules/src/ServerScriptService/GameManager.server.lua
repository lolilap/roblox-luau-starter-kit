local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataManager = require(ReplicatedStorage.Modules.DataManager)

local cache = {}

local function onAdded(player: Player)
	local data = DataManager.loadData(player)
	cache[player] = data

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = data.Coins
	coins.Parent = leaderstats
end

local function onRemoving(player: Player)
	local data = cache[player]
	if data then
		DataManager.saveData(player, data)
		cache[player] = nil
	end
end

Players.PlayerAdded:Connect(onAdded)
Players.PlayerRemoving:Connect(onRemoving)
game:BindToClose(function()
	for _, p in Players:GetPlayers() do
		onRemoving(p)
	end
end)
