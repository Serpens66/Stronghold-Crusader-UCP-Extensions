-- Based on addresses provided by gynt in ucp discord: https://discord.com/channels/426318193603117057/1468395523827437689/1496968345046482995

local common = require("helpers.common")
local BUILDING_TYPES = common.BUILDING_TYPES
local EMAPPER_ENUMS = common.EMAPPER_ENUMS
local BuildingtypeToMapper = common.BuildingtypeToMapper
local _, buildingAvailabilityShort100 = utils.AOBExtract('66 ? ? ? I(? ? ? ?) ? C3 3D D0 07 00 00')
local _, ptrMapPropertiesState = utils.AOBExtract("B9 I( ? ? ? ? ) 89 ? ? ? ? ? 89 ? ? ? ? ? E8 ? ? ? ? 53 6A 0E")
local uiBuildingAvailabilityShort380 = ptrMapPropertiesState  + 0x228

local buildability = {}


---@param buildingType string
---@param bool binary
function buildability.setBuildable(buildingType, binary)
    
    if buildingType=="ALL_GOOD_THINGS" then
      for _,k in ipairs({"DANCINGBEAR","GARDEN","MAYPOLE","SHRINE","STATUE","GARDEN7","GARDEN10"}) do
        buildability.setBuildable(k, 0)
      end
      return
    elseif buildingType=="ALL_BAD_THINGS" then
      for _,k in ipairs({"CESSPIT","CHOPPINGBLOCK","DUNGEON","DUNKINGSTOOL","GALLOWS","GIBBET","STOCKS","STRETCHINGRACK"}) do
        buildability.setBuildable(k, 0)
      end
      return
    end
    
    if type(binary) ~= "number" then error(string.format("binary of wrong type: %s", binary)) end
    
    log(2, string.format("setBuildable: %s => %s", buildingType, binary))
    
    -- not sure if this is needed? hiding in UI should be enough?!
    -- if BUILDING_TYPES[buildingType] then
      -- core.writeInteger(buildingAvailabilityShort100 + (4*common.BUILDING_TYPES[buildingType]), binary)
    -- end
    
    -- hides them in UI
    local eMapperEnumValue = EMAPPER_ENUMS[buildingType]
    if eMapperEnumValue==nil and BuildingtypeToMapper[buildingType] then
      eMapperEnumValue = EMAPPER_ENUMS[BuildingtypeToMapper[buildingType]]
    end
    if eMapperEnumValue~=nil then
      core.writeSmallInteger(uiBuildingAvailabilityShort380 + (2*eMapperEnumValue), binary) -- to disable set 0
    end

end


return buildability