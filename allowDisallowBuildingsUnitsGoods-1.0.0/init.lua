-- https://unofficialcrusaderpatch.com/UnofficialCrusaderPatch3/core.html#core.writeCode
-- https://github.com/UnofficialCrusaderPatch/UnofficialCrusaderPatch3/wiki/Extensions

-- code of helpers and addresses taken from here:
-- https://github.com/gynt/ucp-extension-custom-skirmish-trails


local tradeability = require("helpers.tradeability")
local producibility = require("helpers.producibility")
local recruitability = require("helpers.recruitability")
local buildability = require("helpers.buildability") -- self written

local saved_config = {} -- seems we have to save it, to be able to also use it within core.detourCode function...

-- lua errors fail silently, so use xpcall and this log_error function to print them to ucp log..
local function log_error(err)
  local traceback = debug.traceback~=nil and debug.traceback() or "nil"
  local fullerr = tostring(err)..", traceback:\n"..traceback
  log(0,"ERROR : "..fullerr)
  return fullerr
end
    

return {
  enable = function(self, config)
    -- log(0, "Run enable in init.lua ...")
    saved_config = config
    
    -- call sth on every skirmish start this way:
    local detourLocation, detourSize = core.AOBScan("8B 8C 24 ? ? 00 00 5f 5e 89 ? ? ? ? ? 89 ? ? ? ? ? 89 ? ? ? ? ? 89 ? ? ? ? ? 5B 33 CC"), 7
    core.detourCode(function(registers)
      xpcall(self.disableStuffAtSkirmishStart,log_error,self,saved_config)
      return registers
    end, detourLocation, detourSize)
    
    -- log(0, "end of enable in init.lua")
  end,
  
  disableStuffAtSkirmishStart = function(self, config)
    
    -- log(0, "Skirmish started, "..tostring(config))
        
    for k,v in pairs(config.disableunits) do
      if v then
        recruitability.setUnitRecruitable(k, 0) -- using the same naming like defined in helpers.recruitability
      end
    end

    for k,v in pairs(config.disableweaponproduction) do
      if v then
        producibility.setWeaponProducible(k, 0)
      end
    end

    for k,v in pairs(config.disablegoodstrading) do
      if v then
        tradeability.setTradeable(k, 0)
      end
    end

    for k,v in pairs(config.disablebuildings) do
      if v then
        buildability.setBuildable(k, 0) -- using the same naming like defined in helpers.recruitability
      end
    end
    
  end,
  
  
  
  disable = function(self, config) end,
  
},
{
  public = {
    "disableStuffAtSkirmishStart",
  }
}