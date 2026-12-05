local DEFAULT_BASE_URL = "https://raw.githubusercontent.com/celticslilac/StackedHub/main"
local DETAILED_MESSAGE = "The window, tabs, and controls are ready to try."
local SHORT_MESSAGE = "Preview ready."

local baseUrl = (...) or DEFAULT_BASE_URL

local source = game:HttpGet(baseUrl .. "/core/ui.lua")
local loadUI, compileError = loadstring(source, "@StackedHub/core/ui.lua")
assert(loadUI, compileError)
local ui = loadUI(baseUrl)
local window = ui.createWindow("StackedHub")

local previewState = {
    includeDetails = true,
}

local overviewTab = window:Tab({
    Title = "Overview",
    Icon = "layout-dashboard",
})

overviewTab:Section({ Title = "Preview" })
overviewTab:Button({
    Title = "Show sample notification",
    Desc = "Preview the notification style.",
    Callback = function()
        local message = previewState.includeDetails and DETAILED_MESSAGE or SHORT_MESSAGE
        ui.notify("StackedHub", message)
    end,
})

local settingsTab = window:Tab({
    Title = "Settings",
    Icon = "settings",
})

settingsTab:Section({ Title = "Notifications" })
settingsTab:Toggle({
    Title = "Include details",
    Desc = "Use a longer message in the sample notification.",
    Value = previewState.includeDetails,
    Callback = function(enabled)
        previewState.includeDetails = enabled
    end,
})

overviewTab:Select()
return window
