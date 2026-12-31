if !DEBUG:GetBool() then return end

function ForceSpawnPlayer(ply)
	ply.raidReady = true
	hook.Run("CheckRaidAddPlayers", ply)
end
concommand.Add("efgm_debug_spawn", function(ply, cmd, args) ForceSpawnPlayer(ply) end)

function ForceExtractPlayer(ply)
	if !ply:IsInRaid() then return end
	hook.Run("PlayerExtraction", ply, 67, true, "imgonnaendit")
end
concommand.Add("efgm_debug_extract", function(ply, cmd, args) ForceExtractPlayer(ply) end)

concommand.Add("efgm_debug_forcesave", function(ply, cmd, args)
	SavePlayerData(ply)
end)

function GiveItem(ply, name, count)
	local data = {}
	local def = EFGM.ITEMS[name]
	if def == nil then return end

	if (def.consumableType == "heal" or def.consumableType == "key") and def.consumableValue then
		data.durability = def.consumableValue
	end

	data.count = count or 1

	FlowItemToInventory(ply, name, data)
	ReloadInventory(ply)
end
concommand.Add("efgm_debug_giveitem", function(ply, cmd, args) GiveItem(ply, args[1], args[2]) end)

function WipeInventory(ply)
	ply.inventory = {}
	UpdateInventoryString(ply)

	SendChunkedNet(ply, ply.invStr, "PlayerNetworkInventory")

	CalculateInventoryWeight(ply)
end
concommand.Add("efgm_debug_wipeinventory", function(ply, cmd, args) WipeInventory(ply) end)

function WipeEquipped(ply)
	ply.weaponSlots = {}
	for k, v in pairs(WEAPONSLOTS) do
		ply.weaponSlots[v.ID] = {}
		for i = 1, v.COUNT, 1 do ply.weaponSlots[v.ID][i] = {} end
	end
	UpdateEquippedString(ply)

	SendChunkedNet(ply, ply.equStr, "PlayerNetworkEquipped")

	CalculateInventoryWeight(ply)
end
concommand.Add("efgm_debug_wipeequipped", function(ply, cmd, args) WipeEquipped(ply) end)

function PrintInventory(ply)
	UpdateInventoryString(ply)
	PrintTable(ply.inventory)
end
concommand.Add("efgm_debug_printinventory", function(ply, cmd, args) PrintInventory(ply) end)

function PrintInventoryString(ply)
	UpdateInventoryString(ply)
	print(ply.invStr)
end
concommand.Add("efgm_debug_printinventorystring", function(ply, cmd, args) PrintInventoryString(ply) end)

function PrintEquipped(ply)
	UpdateEquippedString(ply)
	PrintTable(ply.weaponSlots)
end
concommand.Add("efgm_debug_printequipped", function(ply, cmd, args) PrintEquipped(ply) end)

function PrintEquippedString(ply)
	UpdateEquippedString(ply)
	print(ply.equStr)
end
concommand.Add("efgm_debug_printequippedstring", function(ply, cmd, args) PrintEquippedString(ply) end)

-- for save editing and whatnot
function PrintCleanInventoryString(ply)
	local cleanTbl = {}
	cleanTbl = table.Copy(ply.inventory)

	for k, v in ipairs(cleanTbl) do
		v.data.owner = nil
		v.data.timestamp = nil
	end

	local inventoryStr = util.TableToJSON(cleanTbl)
	inventoryStr = util.Compress(inventoryStr)
	inventoryStr = util.Base64Encode(inventoryStr, true)
	print(inventoryStr)
end
concommand.Add("efgm_debug_printinventorystring_clean", function(ply, cmd, args) PrintCleanInventoryString(ply) end)

function PrintCleanEquippedString(ply)
	local cleanTbl = {}
	cleanTbl = table.Copy(ply.weaponSlots)

	for i = 1, #table.GetKeys(WEAPONSLOTS) do
		for k, v in ipairs(cleanTbl[i]) do
			if table.IsEmpty(v) then continue end

			v.data.owner = nil
			v.data.timestamp = nil
		end
	end

	local equippedStr = util.TableToJSON(cleanTbl)
	equippedStr = util.Compress(equippedStr)
	equippedStr = util.Base64Encode(equippedStr, true)
	print(equippedStr)
end
concommand.Add("efgm_debug_printequippedstring_clean", function(ply, cmd, args) PrintCleanEquippedString(ply) end)

function PrintTasks(ply)
	UpdateTaskString(ply)
	PrintTable(ply.tasks)
end
concommand.Add("efgm_debug_printtasks", function(ply, cmd, args) PrintTasks(ply) end)

function PrintTaskString(ply)
	UpdateTaskString(ply)
	print(ply.taskStr)
end
concommand.Add("efgm_debug_printtaskstring", function(ply, cmd, args) PrintTaskString(ply) end)

concommand.Add("efgm_debug_wipestash", function(ply, cmd, args)
	WipeStash(ply)
end)

function PrintStash(ply)
	UpdateStashString(ply)
	PrintTable(ply.stash)
end
concommand.Add("efgm_debug_printstash", function(ply, cmd, args) PrintStash(ply) end)

function PrintStashString(ply)
	UpdateStashString(ply)
	print(ply.stashStr)
end
concommand.Add("efgm_debug_printstashstring", function(ply, cmd, args) PrintStashString(ply) end)

-- for save editing and whatnot
function PrintCleanStashString(ply)
	local cleanTbl = {}
	cleanTbl = table.Copy(ply.stash)

	for k, v in ipairs(cleanTbl) do
		v.data.owner = nil
		v.data.timestamp = nil
	end

	local stashStr = util.TableToJSON(cleanTbl)
	stashStr = util.Compress(stashStr)
	stashStr = util.Base64Encode(stashStr, true)
	print(stashStr)
end
concommand.Add("efgm_debug_printstashstring_clean", function(ply, cmd, args) PrintCleanStashString(ply) end)

concommand.Add("efgm_debug_setmoney", function(ply, cmd, args)
	ply:SetStat("Money", tonumber(args[1]) or 0)
end)

concommand.Add("efgm_debug_resetmarketlimits", function(ply, cmd, args)
	EFGM.SERVER.PLAYERMARKETLIMITS[ply:SteamID64()] = {}
	NetworkMarketLimits(ply)
end)

function PrintSpawnStatuses()
	local spawns = ents.FindByClass("efgm_raid_spawn")

	for _, spawn in ipairs(spawns) do
		print("[" .. string.upper(spawn.SpawnName) .. "]")
		print("pending: " .. tostring(spawn.Pending))
		print("type: " .. spawn.SpawnType)
	end
end
concommand.Add("efgm_debug_printspawns", function(ply, cmd, args) PrintSpawnStatuses() end)

concommand.Add("efgm_debug_mapreport", function(ply, cmd, args)
	local mapReport = {}
	mapReport.spawns = {}
	mapReport.extracts = {}
	mapReport.locations = {}
	mapReport.keys = {}

	for k, v in ipairs(ents.FindByClass("efgm_raid_spawn")) do
		mapReport.spawns[k] = {}
		mapReport.spawns[k].group = v.SpawnGroup
		mapReport.spawns[k].type = v.SpawnType
		local pos = v:GetPos()
		mapReport.spawns[k].pos = {x = pos.x, y = pos.y}
	end

	local hiddenExtracts = 0
	for k, v in ipairs(ents.FindByClass("efgm_extract")) do
		if v.ShowOnMap == false then hiddenExtracts = hiddenExtracts + 1 continue end
		mapReport.extracts[k - hiddenExtracts] = {}
		mapReport.extracts[k - hiddenExtracts].group = v.ExtractGroup
		mapReport.extracts[k - hiddenExtracts].name = v.ExtractName
		mapReport.extracts[k - hiddenExtracts].accessibility = v.Accessibility
		local pos = v:GetPos()
		mapReport.extracts[k - hiddenExtracts].pos = {x = pos.x, y = pos.y}
	end

	local hiddenKeys = 0
	for k, v in ipairs(ents.FindByClass("efgm_key_checker")) do
		if v.ShowOnMap == false then hiddenKeys = hiddenKeys + 1 continue end
		mapReport.keys[k - hiddenKeys] = {}
		mapReport.keys[k - hiddenKeys].name = EFGM.ITEMS[v.KeyName].fullName
		local pos = v:GetPos()
		mapReport.keys[k - hiddenKeys].pos = {x = pos.x, y = pos.y}
	end

	for k, v in ipairs(ents.FindByClass("efgm_location")) do
		mapReport.locations[k] = {}
		mapReport.locations[k].name = v.DisplayName
		mapReport.locations[k].loot = v.LootRating
		local pos = v:GetPos()
		mapReport.locations[k].pos = {x = pos.x, y = pos.y}
	end

	local json = util.TableToJSON(mapReport, tobool(args[2]) or false)
	file.CreateDir("efgmdev")
	file.Write("efgmdev/" .. (args[1] or "map") .. "_mapreport.json", json)
	print("File (" .. (args[1] or "map") .. "_mapreport.json" .. ") written to (garrysmod/data/efgmdev/)!")
end)

concommand.Add("efgm_debug_mapreport_final", function(ply, cmd, args)
	local factorX = tonumber(args[3])
	local factorY = tonumber(args[4])
	local offsetX = tonumber(args[5])
	local offsetY = tonumber(args[6])

	local mapReport = {}
	mapReport.spawns = {}
	mapReport.extracts = {}
	mapReport.locations = {}
	mapReport.keys = {}
	mapReport.factor = {x = factorX, y = factorY}
	mapReport.offset = {x = offsetX, y = offsetY}

	for k, v in ipairs(ents.FindByClass("efgm_raid_spawn")) do
		mapReport.spawns[k] = {}
		mapReport.spawns[k].group = v.SpawnGroup
		mapReport.spawns[k].type = v.SpawnType
		local pos = v:GetPos()
		mapReport.spawns[k].pos = {x = (pos.x * factorX) + offsetX, y = (pos.y * factorY) + offsetY}
	end

	local hiddenExtracts = 0
	for k, v in ipairs(ents.FindByClass("efgm_extract")) do
		if v.ShowOnMap == false then hiddenExtracts = hiddenExtracts + 1 continue end
		mapReport.extracts[k - hiddenExtracts] = {}
		mapReport.extracts[k - hiddenExtracts].group = v.ExtractGroup
		mapReport.extracts[k - hiddenExtracts].name = v.ExtractName
		mapReport.extracts[k - hiddenExtracts].accessibility = v.Accessibility
		local pos = v:GetPos()
		mapReport.extracts[k - hiddenExtracts].pos = {x = (pos.x * factorX) + offsetX, y = (pos.y * factorY) + offsetY}
	end

	local hiddenKeys = 0
	for k, v in ipairs(ents.FindByClass("efgm_key_checker")) do
		if v.ShowOnMap == false then hiddenKeys = hiddenKeys + 1 continue end
		mapReport.keys[k - hiddenKeys] = {}
		mapReport.keys[k - hiddenKeys].name = EFGM.ITEMS[v.KeyName].fullName
		local pos = v:GetPos()
		mapReport.keys[k - hiddenKeys].pos = {x = (pos.x * factorX) + offsetX, y = (pos.y * factorY) + offsetY}
	end

	for k, v in ipairs(ents.FindByClass("efgm_location")) do
		mapReport.locations[k] = {}
		mapReport.locations[k].name = v.DisplayName
		mapReport.locations[k].loot = v.LootRating
		local pos = v:GetPos()
		mapReport.locations[k].pos = {x = (pos.x * factorX) + offsetX, y = (pos.y * factorY) + offsetY}
	end

	local json = util.TableToJSON(mapReport, tobool(args[2]) or false)
	file.CreateDir("efgmdev")
	file.Write("efgmdev/" .. (args[1] or "map") .. "_mapreport_FINAL.json", json)
	print("File (" .. (args[1] or "map") .. "_mapreport_FINAL.json" .. ") written to (garrysmod/data/efgmdev/)!")
end)
