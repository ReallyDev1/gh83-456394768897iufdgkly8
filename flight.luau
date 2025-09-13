-- Simple Fly Script
local Player = game:GetService("Players").LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- Configuration
local FLY_KEY = Enum.KeyCode.T -- Change this to whatever key you want
getgenv().Flightspeed = 25
-- Don't touch these
local Flying = false
local BodyGyro = nil
local BodyVelocity = nil

-- Toggle flying on/off
local function ToggleFly()
    Flying = not Flying
    
    if Flying then
        -- Create flight controls
        BodyGyro = Instance.new("BodyGyro")
        BodyVelocity = Instance.new("BodyVelocity")
        
        -- Configure gyro for stability
        BodyGyro.P = 10000
        BodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        BodyGyro.CFrame = RootPart.CFrame
        BodyGyro.Parent = RootPart
        
        -- Configure velocity for movement
        BodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        BodyVelocity.Velocity = Vector3.new(0, 0, 0)
        BodyVelocity.Parent = RootPart
        
        Humanoid.PlatformStand = true
        print("Flight enabled! Use WASD to move, space/ctrl to go up/down")
    else
        -- Clean up flight controls
        if BodyGyro then BodyGyro:Destroy() end
        if BodyVelocity then BodyVelocity:Destroy() end
        
        Humanoid.PlatformStand = false
        print("Flight disabled")
    end
end

-- Handle movement while flying
game:GetService("RunService").Heartbeat:Connect(function()
    if Flying and RootPart and BodyVelocity then
        -- Get camera direction
        local Camera = workspace.CurrentCamera
        local LookVector = Camera.CFrame.LookVector
        local RightVector = Camera.CFrame.RightVector
        
        -- Movement vectors
        local Forward = 0
        local Backward = 0
        local Left = 0
        local Right = 0
        local Up = 0
        local Down = 0
        
        -- Check movement keys
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.W) then Forward = 1 end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.S) then Backward = 1 end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.A) then Left = 1 end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.D) then Right = 1 end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.Space) then Up = 1 end
        if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.LeftControl) then Down = 1 end
        
        -- Calculate movement direction
        local MoveDirection = (LookVector * (Forward - Backward)) + 
                            (RightVector * (Right - Left)) + 
                            Vector3.new(0, (Up - Down), 0)
        
        -- Apply movement
        BodyVelocity.Velocity = MoveDirection * getgenv().Flightspeed
        BodyGyro.CFrame = Camera.CFrame
    end
end)

-- Keybind to toggle flying
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == FLY_KEY then
        ToggleFly()
    end
end)

-- Clean up when character respawns
Player.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = newChar:WaitForChild("Humanoid")
    RootPart = newChar:WaitForChild("HumanoidRootPart")
    Flying = false -- Reset flying state on respawn
end)

print("Simple Fly Script loaded! Press", FLY_KEY, "to toggle flying")