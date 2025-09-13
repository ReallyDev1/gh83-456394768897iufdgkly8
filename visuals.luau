local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

getgenv().LightingEnabled = true
getgenv().FOV_Enabled = false
getgenv().FOV_Value = 120

RunService.RenderStepped:Connect(function(deltaTime)
    if getgenv().LightingEnabled then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
        Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
        Lighting.ExposureCompensation = 0
        Lighting.FogColor = Color3.fromRGB(255, 255, 255)
        Lighting.FogEnd = 100000
        Lighting.FogStart = 0
        Lighting.DepthOfField.Enabled = false
        Lighting.Bloom.Enabled = false
        Lighting.ClockTime = 12
    end

    if getgenv().FOV_Enabled then
        local camera = workspace.CurrentCamera
        if camera then
            camera.FieldOfView = getgenv().FOV_Value
        end
    end
end)