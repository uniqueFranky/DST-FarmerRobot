print("farmer robot activated")

local LOAD = require("actions/load")
local AUTO_FILL = require("actions/auto_fill")
local AUTO_POUT_WATER = require("actions/auto_pour_water")

AddAction(LOAD)
AddAction(AUTO_FILL)
AddAction(AUTO_POUT_WATER)

PrefabFiles = {"farmer_storage_robot"}

GLOBAL.global("mods")
if GLOBAL.mods == nil then
    GLOBAL.mods = {}
end
GLOBAL.assert(type(GLOBAL.mods) == "table", string.format("Type of GLOBAL.mods is %s, expected table; caused most probably by incompatibility between mods.", type(GLOBAL.mods)))
GLOBAL.assert(GLOBAL.mods.FarmerRobot == nil, string.format("GLOBAL.mods.FarmerRobot is %s, expected nil; caused most probably by incompatibility between mods.", tostring(GLOBAL.mods.FarmerRobot)))
GLOBAL.mods.FarmerRobot = {}
GLOBAL.mods.FarmerRobot.ENABLE_PLANT = GetModConfigData("enable_auto_plant")