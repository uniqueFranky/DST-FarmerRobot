require "behaviours/standstill"
local StorageRobotCommon = require "prefabs/storage_robot_common"

---------------------------------------------------------------------------------------------------

-- Table shared by all storage robots.
-- Keeping this for mods / people spawning more of them.
local ignorethese = { --[[ [item] = worker ]] }

local StorageRobotBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

function StorageRobotBrain:IgnoreItem(item)
    self:UnignoreItem()

    self._targetitem = item
    self._targetitem_event_onputininventory = function()
        self:UnignoreItem()
    end

    ignorethese[item] = self.inst
    item:ListenForEvent("onputininventory", self._targetitem_event_onputininventory)
end

function StorageRobotBrain:UnignoreItem()
    if self._targetitem then
        ignorethese[self._targetitem] = nil
        if self._targetitem_event_onputininventory ~= nil then
            if self._targetitem:IsValid() then
                self._targetitem:RemoveEventCallback("onputininventory", self._targetitem_event_onputininventory)
            end
            self._targetitem_event_onputininventory = nil
        end
        self._targetitem = nil
    end
end

function StorageRobotBrain:ShouldIgnoreItem(item)
    return ignorethese[item] ~= nil and ignorethese[item] ~= self.inst
end

---------------------------------------------------------------------------------------------------

local function FindFirstEntityWithTag(inst, tag)
    local x, y, z = StorageRobotCommon.GetSpawnPoint(inst):Get()
    local ents = TheSim:FindEntities(x, y, z, TUNING.STORAGE_ROBOT_WORK_RADIUS, {tag}, nil)
    for i, ent in ipairs(ents) do
        return ent
    end
    return nil
end

local function FindAllEntitiesWithTag(inst, tag)
    local x, y, z = StorageRobotCommon.GetSpawnPoint(inst):Get()
    local ents = TheSim:FindEntities(x, y, z, TUNING.STORAGE_ROBOT_WORK_RADIUS, {tag}, nil)
    return ents
end

local function FindSeedToPickup_filter(inst, item, match_item)
    -- Ignore ourself and other storage robots.
    if item:HasTag("storagerobot") then
        return
    end

    if not (item.components.inventoryitem ~= nil and
        item.components.inventoryitem.canbepickedup and
        item.components.inventoryitem.cangoincontainer)
    then
        return
    end

    if item.components.inventoryitem:IsHeld() and item.components.inventoryitem.owner.components.inventory ~= nil then -- the item is held by player
        return
    end

    if item.Physics ~= nil and item.Physics:IsActive() and checkbit(item.Physics:GetCollisionMask(), inst.Physics:GetCollisionGroup()) then
        return -- No items with physics and that we collide with, like pickable creatures, moles...
    end

    if not item:IsOnPassablePoint() or item:GetCurrentPlatform() ~= inst:GetCurrentPlatform() then
        return
    end

    if inst.brain ~= nil and inst.brain:ShouldIgnoreItem(item) then
        return
    end

    if match_item ~= nil and not (item.prefab == match_item.prefab and item.skinname == match_item.skinname) then
        return
    end

    if item.components.bait ~= nil and item.components.bait.trap ~= nil then -- Do not steal baits.
        return
    end

    if item.components.trap ~= nil then
        return
    end

    if FindFirstEntityWithTag(inst, "soil") == nil then
        return
    end

    return item
end

local PICKUP_MUST_TAGS =
{
    "_inventoryitem",
    "deployedfarmplant"
}

local function FindSeedToPickup(inst, match_item)
    local x, y, z    = inst.Transform:GetWorldPosition()
    local sx, xy, sz = StorageRobotCommon.GetSpawnPoint(inst):Get()

    local ents = TheSim:FindEntities(x, y, z, TUNING.STORAGE_ROBOT_WORK_RADIUS, PICKUP_MUST_TAGS, nil)

    for i, ent in ipairs(ents) do
        if ent:GetDistanceSqToPoint(sx, xy, sz) <= TUNING.STORAGE_ROBOT_WORK_RADIUS * TUNING.STORAGE_ROBOT_WORK_RADIUS then
            local item = FindSeedToPickup_filter(inst, ent, match_item)
            if item ~= nil then
                return item
            end
        end
    end
end

local function PickUpSeedAction(inst)
    if not mods.FarmerRobot.ENABLE_PLANT then 
        return 
    end
	if inst.LOW_BATTERY_GOHOME and
		inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT and
		StorageRobotCommon.GetSpawnPoint(inst)
	then
		return
	end

    local activeitem = inst.components.inventory:GetActiveItem()

    if activeitem ~= nil then
        inst.components.inventory:DropItem(activeitem, true, true)
    end

    ----------------

    local item = inst.components.inventory:GetFirstItemInAnySlot()

    if item and (item.components.stackable == nil or item.components.stackable:IsFull()) then
        return
    end

    ----------------

    item = FindSeedToPickup(inst, item)

    if item == nil then
        return
    end

    inst.brain:IgnoreItem(item)

    if item.components.inventoryitem:IsHeld() then
        local container = item.components.inventoryitem.owner
        return BufferedAction(inst, container, ACTIONS.LOAD, item, nil, nil, nil, nil, nil, inst.PICKUP_ARRIVE_DIST)
    end

    return BufferedAction(inst, item, ACTIONS.PICKUP, nil, nil, nil, nil, nil, nil, inst.PICKUP_ARRIVE_DIST)
end

---------------------------------------------------------------------------------------------------

local function PlantAction(inst)
    if not mods.FarmerRobot.ENABLE_PLANT then 
        return 
    end
	if inst.LOW_BATTERY_GOHOME and
		inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT and
		StorageRobotCommon.GetSpawnPoint(inst)
	then
		return
	end

    local item = inst.components.inventory:GetFirstItemInAnySlot() or inst.components.inventory:GetActiveItem() -- This is intentionally backwards to give the bigger stacks first.

    if item == nil then
        return nil
    end

    inst.brain:UnignoreItem()

    if item:HasTag("deployedfarmplant") then -- find a farm to plant the seed
        local farm = FindFirstEntityWithTag(inst, "soil")
        if farm ~= nil then
            return BufferedAction(inst, farm, ACTIONS.PLANTSOIL, item, nil, nil, nil, nil, nil, inst.PICKUP_ARRIVE_DIST)
        end
    end
    return nil
    
end

---------------------------------------------------------------------------------------------------

local function FillAction(inst)
	if inst.LOW_BATTERY_GOHOME and
		inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT and
		StorageRobotCommon.GetSpawnPoint(inst)
	then
		return
	end

    local waterSource = FindFirstEntityWithTag(inst, "watersource")
    if waterSource == nil then
        return
    end

    if inst.components.chargableonceusage.usage > 0 then
        return
    end

    return BufferedAction(inst, waterSource, ACTIONS.AUTO_FILL, inst)
end


local function WaterAction(inst)
	if inst.LOW_BATTERY_GOHOME and
		inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT and
		StorageRobotCommon.GetSpawnPoint(inst)
	then
		return
	end

    if inst.components.chargableonceusage.usage < 1 then
        return
    end

    local plants = FindAllEntitiesWithTag(inst, "farm_plant")
    for i, v in ipairs(plants) do
        if v.components.farmplantstress ~= nil and v.components.farmplantstress.stressors_testfns["moisture"] ~= nil then
            if v.components.farmplantstress.stressors_testfns["moisture"](v, nil, true) then
                return BufferedAction(inst, v, ACTIONS.AUTO_POUR_WATER, inst, nil, nil, nil, nil, nil, inst.PICKUP_ARRIVE_DIST)
            end
        end
    end
end

---------------------------------------------------------------------------------------------------

local function GoHomeAction(inst)
    local pos = StorageRobotCommon.GetSpawnPoint(inst)

    if pos == nil then
        return
    end

    inst.brain:UnignoreItem()

    local item = inst.components.inventory:GetFirstItemInAnySlot() or inst.components.inventory:GetActiveItem() -- This is intentionally backwards to give the bigger stacks first.

	--V2C: Why are we doing work in a GET action function?
    if item ~= nil then
        inst.components.inventory:DropItem(item, true, true)
    end

	--V2C: Why are we not using Leash?
	--     For now, just adding this min-dist check so we don't get locked in this node forever.
	if inst:GetDistanceSqToPoint(pos) < 0.25 then
		return
	end
    return BufferedAction(inst, nil, ACTIONS.WALKTO, nil, pos, nil, 0.2)
end

---------------------------------------------------------------------------------------------------

local function TendToPlantAction(inst)
    if inst.LOW_BATTERY_GOHOME and
		inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT and
		StorageRobotCommon.GetSpawnPoint(inst)
	then
		return
	end

    local plant = FindFirstEntityWithTag(inst, "tendable_farmplant")
    if plant == nil then
        return
    end
    return BufferedAction(inst, plant, ACTIONS.INTERACT_WITH, nil, nil, nil, nil, nil, nil, inst.PICKUP_ARRIVE_DIST)
end

---------------------------------------------------------------------------------------------------

local function GetTilesWithPlants(inst)
    local plants = FindAllEntitiesWithTag(inst, "farm_plant")
    local results = {}
    local seen_tiles = {}

    for i, plant in ipairs(plants) do
        local x, y, z = plant.Transform:GetWorldPosition()
        local tile_x, tile_y = TheWorld.Map:GetTileCoordsAtPoint(x, y, z)
        local key = tile_x .. "," .. tile_y
        if not seen_tiles[key] then
            table.insert(results, {tile_x, tile_y})
            seen_tiles[key] = true
        end
    end
    return results
end

local function GetPlantsOnTile(tile_x, tile_y)
    local x, y, z = TheWorld.Map:GetTileCenterPoint(tile_x, tile_y)
    local nearby_plants = TheSim:FindEntities(x, y, z, TILE_SCALE / 2 * 1.1, { "farm_plant" }, nil)
    local results = {}
    for i, plant in ipairs(nearby_plants) do
        local px, py, pz = plant.Transform:GetWorldPosition()
        local ptx, pty = TheWorld.Map:GetTileCoordsAtPoint(px, py, pz)
        if ptx == tile_x and pty == tile_y then
            table.insert(results, plant)
        end
    end
    return results
end

local function CalculateNutrientsNeededOnTile(tile_x, tile_y)
    local needed = {0, 0, 0}
    local n1, n2, n3 = TheWorld.components.farming_manager:GetTileNutrients(tile_x, tile_y)
    local nutrients = {n1, n2, n3}
    local plants = GetPlantsOnTile(tile_x, tile_y)

    for _, plant in ipairs(plants) do
        local consume = plant.plant_def and plant.plant_def.nutrient_consumption or {0, 0, 0}
        local restore = plant.plant_def and plant.plant_def.nutrient_restoration or {0, 0, 0}
        local num_restore = 0
        local total_consume = 0

        for n_type = 1, 3 do
            if nutrients[n_type] >= consume[n_type] then
                nutrients[n_type] = nutrients[n_type] - consume[n_type]
            else
                needed[n_type] = needed[n_type] + (consume[n_type] - nutrients[n_type])
                nutrients[n_type] = 0
            end
            total_consume = total_consume + consume[n_type]
            if restore[n_type] then
                num_restore = num_restore + 1
            end
        end

        if num_restore > 0 then
            for n_type = 1, 3 do
                if restore[n_type] then
                    nutrients[n_type] = nutrients[n_type] + (total_consume / num_restore)
                end
            end
        end
    end

    return needed
end

---------------------------------------------------------------------------------------------------


function StorageRobotBrain:OnStart()
    local root = PriorityNode(
    {
        WhileNode( function() return not self.inst.sg:HasAnyStateTag("busy", "broken") end, "NO BRAIN WHEN BUSY OR BROKEN",
            PriorityNode({
                DoAction( self.inst, PickUpSeedAction,      "Pick Up Seed",    true ),
                DoAction( self.inst, PlantAction,       "Plant Seed",      true ),
                DoAction( self.inst, TendToPlantAction, "Tend to Plant",   true ),
                DoAction(self.inst, FillAction, "Fill up the water", true),
                DoAction(self.inst, WaterAction, "Water the plants", true),
                -- ActionNode(function() 
                --     local tiles = GetTilesWithPlants(self.inst)
                --     for i, tile in ipairs(tiles) do
                --         local tx = tile[1]
                --         local ty = tile[2]
                --         local needed = CalculateNutrientsNeededOnTile(tx, ty)
                --     end
                -- end),
                DoAction( self.inst, GoHomeAction,      "Return to spawn", true ),
				ParallelNode{
					StandStill(self.inst),
					SequenceNode{
						ParallelNodeAny{
							WaitNode(6),
							ConditionWaitNode(function()
								return self.inst.LOW_BATTERY_GOHOME
									and self.inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT
							end),
						},
						ActionNode(function()
							self.inst:PushEvent("sleepmode")
						end),
					},
				},
            }, .25)
        ),
    }, .25)

    self.bt = BT(self.inst, root)
end

function StorageRobotBrain:OnStop()
	self:UnignoreItem()
end

function StorageRobotBrain:OnInitializationComplete()
    StorageRobotCommon.UpdateSpawnPoint(self.inst, true)
end

return StorageRobotBrain
