cleardrawcache()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

getgenv().CrosshairEnabled = true
getgenv().CrosshairColor = Color3.fromRGB(0, 255, 242)
getgenv().CrosshairSize = 2

local camera = Workspace.CurrentCamera

local crosshair = Drawing.new("Circle")
crosshair.Filled = true
crosshair.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
crosshair.Radius = getgenv().CrosshairSize
crosshair.Thickness = 1
crosshair.Color = getgenv().CrosshairColor
crosshair.Visible = true

print("Created Crosshair")