local DEFAULT_BASE_URL = "https://raw.githubusercontent.com/celticslilac/StackedHub/main"
local DEMO_MODULE_PATH = "games/example.lua"

-- Register future games as [placeId] = "games/module-name.lua".
local modulePathByPlaceId = {}

local baseUrl = (...) or DEFAULT_BASE_URL
local placeId = game.PlaceId
local modulePath = modulePathByPlaceId[placeId]

if not modulePath then
    if next(modulePathByPlaceId) then
        warn(("[StackedHub] Unsupported place: %d"):format(placeId))
        return
    end
    modulePath = DEMO_MODULE_PATH
end

local moduleSource = game:HttpGet(baseUrl .. "/" .. modulePath)
local runGameModule, compileError = loadstring(moduleSource, "@StackedHub/" .. modulePath)
assert(runGameModule, compileError)
return runGameModule(baseUrl)
