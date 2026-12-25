# Roblox Luau Starter Kit

An open-source starter kit and utility library for Roblox game developers written in Luau.  
This project provides clean, documented examples of player data persistence, leaderstats, client-side HUD, and reusable table utilities for beginner and intermediate Roblox developers.

## Features

- **DataManager** — safe `DataStoreService` wrapper with `pcall` error handling and automatic save on player leave / server shutdown.
- **GameManager** — server-side `leaderstats` setup and player data caching.
- **ClientHUD** — simple client-side coin counter UI using `ScreenGui` and `TextLabel`.
- **TableUtils** — reusable `deepCopy` and `shuffle` helpers.

## Purpose

Most starter scripts for Roblox are either closed-source or lack proper error handling. This kit aims to fill that gap by providing readable, well-structured Luau modules under the MIT License. Developers can use it as a foundation for their own Roblox games and learn best practices for client-server separation and DataStore usage.

## Project Structure

```text
src/
├── ReplicatedStorage/
│   └── Modules/
│       ├── DataManager.lua
│       └── TableUtils.lua
├── ServerScriptService/
│   └── GameManager.server.lua
└── StarterPlayer/
    └── StarterPlayerScripts/
        └── ClientHUD.client.lua
```

## Source Code

### `src/ReplicatedStorage/Modules/DataManager.lua`

```lua
--!strict
-- DataManager.lua
-- Safe wrapper for Roblox DataStoreService with error handling.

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
		return {
			Coins = tonumber(result.Coins) or 0,
		}
	end

	if not success then
		warn("[DataManager] Load failed for " .. player.Name .. ": " .. tostring(result))
	end

	return table.clone(DEFAULT_DATA)
end

function DataManager.saveData(player: Player, data: PlayerData): boolean
	local success, err = pcall(function()
		playerStore:SetAsync("Player_" .. player.UserId, data)
	end)

	if not success then
		warn("[DataManager] Save failed for " .. player.Name .. ": " .. tostring(err))
		return false
	end

	return true
end

return DataManager
```

### `src/ReplicatedStorage/Modules/TableUtils.lua`

```lua
--!strict
-- TableUtils.lua
-- Useful helper functions for working with Luau tables.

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
```

### `src/ServerScriptService/GameManager.server.lua`

```lua
-- GameManager.server.lua
-- Creates leaderstats, loads player data, and saves on leave.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataManager = require(ReplicatedStorage.Modules.DataManager)

local playerDataCache: {[Player]: DataManager.PlayerData} = {}

local function onPlayerAdded(player: Player)
	local data = DataManager.loadData(player)
	playerDataCache[player] = data

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = data.Coins
	coins.Parent = leaderstats

	coins.Changed:Connect(function(newValue)
		data.Coins = newValue
	end)
end

local function onPlayerRemoving(player: Player)
	local data = playerDataCache[player]
	if data then
		DataManager.saveData(player, data)
		playerDataCache[player] = nil
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		onPlayerRemoving(player)
	end
end)
```

### `src/StarterPlayer/StarterPlayerScripts/ClientHUD.client.lua`

```lua
-- ClientHUD.client.lua
-- Simple coin HUD for the local player.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local function setupUI()
	local leaderstats = player:WaitForChild("leaderstats")
	local coins = leaderstats:WaitForChild("Coins")

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CoinHUD"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 200, 0, 50)
	frame.Position = UDim2.new(0, 10, 0, 10)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.BackgroundTransparency = 0.2
	frame.Parent = screenGui

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 215, 0)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.Text = "Coins: " .. tostring(coins.Value)
	label.Parent = frame

	coins.Changed:Connect(function(value)
		label.Text = "Coins: " .. tostring(value)
	end)
end

setupUI()
```

## How to Use in Roblox Studio

1. Open Roblox Studio and create a new Baseplate place.
2. Create the folders according to the structure above.
3. Add `DataManager.lua` and `TableUtils.lua` as `ModuleScript` objects in `ReplicatedStorage/Modules`.
4. Add `GameManager.server.lua` as a `Script` in `ServerScriptService`.
5. Add `ClientHUD.client.lua` as a `LocalScript` in `StarterPlayerScripts`.
6. Enable **API Services** in Game Settings to allow DataStore access.

## Roadmap

- [x] DataStore wrapper with error handling
- [x] Leaderstats & coin HUD example
- [x] Reusable table helpers
- [ ] Inventory template module
- [ ] Safe RemoteEvent wrapper
- [ ] Expanded documentation and tutorials

## License

MIT License. Free to use, modify, and distribute.
