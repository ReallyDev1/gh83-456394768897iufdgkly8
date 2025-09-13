local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Configuration
getgenv().spinSpeed = 2500 -- Adjust this value to change rotation speed

-- Main spin loop
local connection
connection = RunService.Heartbeat:Connect(function(deltaTime)
    if not HumanoidRootPart or not HumanoidRootPart:IsDescendantOf(workspace) then
        -- Character changed or removed, reconnect
        connection:Disconnect()
        Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
        connection = RunService.Heartbeat:Connect(function() end) -- Recreate connection
        return
    end
    
    -- Rotate the character
    HumanoidRootPart.CFrame = HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(getgenv().spinSpeed * deltaTime), 0)
end)