local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

getgenv().SpiderClimbEnabled = true

local buildings = workspace.Buildings

local lPlr = Players.LocalPlayer
local lChar = lPlr.Character or lPlr.CharacterAdded:Wait()
local hrp = lChar:WaitForChild("HumanoidRootPart")

local raycastParams = RaycastParams.new()
raycastParams.FilterDescendantsInstances = {lChar}
raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

local canSpiderman = false

local jumping = false
local jumpCD = false

lPlr.CharacterAdded:Connect(function(character)
    lChar = character
    hrp = character:WaitForChild("HumanoidRootPart")

    raycastParams.FilterDescendantsInstances = {lChar}
end)

RunService.RenderStepped:Connect(function(deltaTime)
    if jumping and not jumpCD then
        jumpCD = true
        local lHum = lChar:FindFirstChildOfClass("Humanoid")
        lHum:ChangeState(Enum.HumanoidStateType.Jumping)
        task.wait(0.1)
        jumpCD = false
    end

    if getgenv().SpiderClimbEnabled then
        local ray = workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 5, raycastParams)

        canSpiderman = ray and ray.Instance:IsDescendantOf(buildings)
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end
    if input.KeyCode == Enum.KeyCode.Space then
        if canSpiderman and lChar and lChar:FindFirstChild("Humanoid") then
            jumping = true
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end
    if input.KeyCode == Enum.KeyCode.Space then
        if lChar and lChar:FindFirstChild("Humanoid") then
            jumping = false
        end
    end
end)