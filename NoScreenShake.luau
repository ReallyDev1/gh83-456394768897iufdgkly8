local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local plr = Players.LocalPlayer
local scripts = plr.PlayerScripts
local screenShake: LocalScript = scripts.ScreenShake

RunService.RenderStepped:Connect(function(deltaTime)
    if screenShake.Enabled then
        screenShake.Enabled = false
    end
end)