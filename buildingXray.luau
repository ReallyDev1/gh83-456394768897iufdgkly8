local UserInputService = game:GetService("UserInputService")
local buildings = workspace.Buildings

getgenv().XrayKey = Enum.KeyCode.X

local xray = false

UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end
    if input.KeyCode == getgenv().XrayKey then
        xray = not xray
        for _, building in pairs(buildings:GetChildren()) do
            if string.find(building.Name, "Frame") then
                continue
            end
            for _, g in pairs(building:GetChildren() )do
                if g:IsA("BasePart") then
                    g.Transparency = xray and 0.5 or 0
                end
            end
        end
    end
end)