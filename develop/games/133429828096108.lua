--!strict

local PLACE_ID = 133429828096108
local REFRESH_INTERVAL = 0.5
local UNAVAILABLE = "Unavailable"

if game.PlaceId ~= PLACE_ID then
    warn(("[stacked] This panel requires place %d."):format(PLACE_ID))
    return nil
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local localPlayer = Players.LocalPlayer
if not localPlayer then
    warn("[stacked] Open this panel from a Roblox client.")
    return nil
end

local _, ui = ...
assert(ui, "[stacked] Build this development module with build-dev.ps1.")

local function readHud(): (string, string)
    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    local hud = playerGui and playerGui:FindFirstChild("Hud")
    if not hud or not hud:IsA("ScreenGui") or not hud.Enabled then
        return "Session", "Waiting for the game HUD."
    end

    local matchRoot = hud:FindFirstChild("HudRoot")
    if not matchRoot then
        if hud:FindFirstChild("LobbyHudRoot") then
            return "Lobby", "The server roster is listed below."
        end
        return "Session", "Waiting for the game HUD."
    end

    local raidTop = matchRoot:FindFirstChild("RaidTop")
    local raidText = raidTop and raidTop:FindFirstChild("RaidText")
    if raidTop and raidTop:IsA("GuiObject") and raidTop.Visible
        and raidText and raidText:IsA("TextLabel") and raidText.Visible then
        local status = raidText.ContentText
        return "Raid", status ~= "" and status or "Waiting for raid status."
    end

    local waveCard = matchRoot:FindFirstChild("WaveCard")
    if not waveCard or not waveCard:IsA("GuiObject") or not waveCard.Visible then
        return "Match", "The wave HUD is hidden."
    end

    -- The wave card's two labels are unnamed. Read the heading before the status line.
    local labels: {TextLabel} = {}
    for _, child in waveCard:GetChildren() do
        if child:IsA("TextLabel") and child.Visible and child.ContentText ~= "" then
            table.insert(labels, child)
        end
    end
    table.sort(labels, function(first, second)
        return first.Position.Y.Offset < second.Position.Y.Offset
    end)

    local lines = {}
    for _, label in labels do
        table.insert(lines, label.ContentText)
    end
    return "Match", #lines > 0 and table.concat(lines, "\n") or "Waiting for wave status."
end

local function readRoster(): (string, string)
    local players = Players:GetPlayers()
    table.sort(players, function(first, second)
        return first.Name:lower() < second.Name:lower()
    end)

    local names = {}
    for _, player in players do
        table.insert(names, "@" .. player.Name)
    end
    return ("Server roster (%d)"):format(#players), #names > 0 and table.concat(names, "\n") or "No connected players."
end

local function formatMetric(read: () -> number, format: string): string
    local ok, value = pcall(read)
    if not ok or type(value) ~= "number" or value <= 0 or value >= math.huge or value ~= value then
        return UNAVAILABLE
    end
    return format:format(value)
end

local function readDiagnostics(): string
    local total = formatMetric(function()
        return Stats:GetTotalMemoryUsageMb()
    end, "%.1f MB")
    local sounds = UNAVAILABLE
    local textures = UNAVAILABLE
    if Stats.MemoryTrackingEnabled then
        sounds = formatMetric(function()
            return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Sounds)
        end, "%.1f MB")
        textures = formatMetric(function()
            return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)
        end, "%.1f MB")
    end
    local frame = formatMetric(function()
        return Stats.FrameTime * 1000
    end, "%.1f ms")

    return ("Total memory: %s\nSound memory: %s\nTexture memory: %s\nLatest frame: %s"):format(total, sounds, textures, frame)
end

local function createReadout(tab, title: string, description: string)
    local paragraph = tab:Paragraph({ Title = title, Desc = description })
    return function(nextTitle: string, nextDescription: string)
        if title ~= nextTitle then
            paragraph:SetTitle(nextTitle)
            title = nextTitle
        end
        if description ~= nextDescription then
            paragraph:SetDesc(nextDescription)
            description = nextDescription
        end
    end
end

local window = ui.createWindow("Stacked Admin")
local sessionTab = window:Tab({ Title = "Session" })
local diagnosticsTab = window:Tab({ Title = "Diagnostics" })
local updateSession = createReadout(sessionTab, "Session", "Waiting for the game HUD.")
local updateRoster = createReadout(sessionTab, "Server roster", "Loading players.")
local updateDiagnostics = createReadout(diagnosticsTab, "Client performance", "Reading client metrics.")

local function refresh()
    local mode, status = readHud()
    local rosterTitle, rosterText = readRoster()
    updateSession(mode, status)
    updateRoster(rosterTitle, rosterText)
    updateDiagnostics("Client performance", readDiagnostics())
end

sessionTab:Select()
refresh()

local elapsed = 0
local refreshConnection = RunService.Heartbeat:Connect(function(deltaTime)
    if window.Closed or window.Destroyed then
        return
    end
    elapsed += deltaTime
    if elapsed >= REFRESH_INTERVAL then
        elapsed = 0
        refresh()
    end
end)
window:OnDestroy(function()
    refreshConnection:Disconnect()
end)

return window
