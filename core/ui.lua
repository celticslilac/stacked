local baseUrl, windUI = ...

if not windUI then
    assert(type(baseUrl) == "string", "[stacked] A base URL is required to load WindUI.")
    local windUISource = game:HttpGet(baseUrl .. "/vendor/windui.lua")
    local loadWindUI, compileError = loadstring(windUISource, "@stacked/vendor/windui.lua")
    assert(loadWindUI, compileError)
    windUI = loadWindUI()
end

local grayscaleTheme = table.clone(windUI:GetThemes().Dark)
grayscaleTheme.Name = "stacked"
for property, value in pairs(grayscaleTheme) do
    if typeof(value) == "Color3" then
        local brightness = 0.2126 * value.R + 0.7152 * value.G + 0.0722 * value.B
        grayscaleTheme[property] = Color3.new(brightness, brightness, brightness)
    end
end
windUI:AddTheme(grayscaleTheme)

local ui = {}

function ui.createWindow(title)
    return windUI:CreateWindow({
        Title = title,
        Icon = "layers",
        Theme = grayscaleTheme.Name,
        Size = UDim2.fromOffset(640, 430),
        Topbar = {
            Height = 44,
            ButtonsType = "Default",
        },
    })
end

function ui.notify(title, content)
    windUI:Notify({
        Title = title,
        Content = content,
        Duration = 3,
    })
end

return ui
