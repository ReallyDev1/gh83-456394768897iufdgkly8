local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local lPlr = Players.LocalPlayer

getgenv().WalkspeedEnabled = true
getgenv().AlwaysOn = true
getgenv().Walkspeed = 25

getgenv().WalkspeedKeybind = Enum.KeyCode.LeftAlt

local keyHeldDown = false

-- Initialize global if not set
if getgenv().IsPlayerDashing == nil then
    getgenv().IsPlayerDashing = false
end

UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end

    if input.KeyCode == getgenv().WalkspeedKeybind then
        keyHeldDown = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessedEvent)
    if input == getgenv().WalkspeedKeybind then
        keyHeldDown = false
    end
end)

RunService.RenderStepped:Connect(function(deltaTime)
    local lChar = lPlr.Character
    if not lChar then return end
    local lHum = lChar:FindFirstChildOfClass("Humanoid")
    local lRoot = lChar:FindFirstChild("HumanoidRootPart")
    if not lHum or not getgenv().WalkspeedEnabled or not lRoot then
        return
    end
    
    if getgenv().AlwaysOn or keyHeldDown then
        if getgenv().IsPlayerDashing then
            return
        end

        if lHum and lHum.MoveDirection.Magnitude > 0 then
            local walkSpeed = lHum.WalkSpeed
            local newWalkSpeed = getgenv().Walkspeed - walkSpeed
            
            lRoot.CFrame = lRoot.CFrame + (lHum.MoveDirection * newWalkSpeed * deltaTime)
        end
    end
end)