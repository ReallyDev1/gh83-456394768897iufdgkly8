local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Wait for player to load
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

local Camera = workspace.CurrentCamera

-- Silent aim settings
local SilentAimEnabled = true
local FOVCircleEnabled = true
local FOVRadius = 100  -- FOV circle radius in pixels
local TeamCheck = false
local VisibleCheck = false

-- FOV Circle drawing
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = FOVCircleEnabled
FOVCircle.Radius = FOVRadius
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Thickness = 2
FOVCircle.Transparency = 1
FOVCircle.Filled = false
FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

local FOVTracer = Drawing.new("Line")
FOVTracer.Visible = false
FOVTracer.Color = Color3.fromRGB(255, 255, 255)
FOVTracer.Thickness = 1
FOVTracer.Transparency = 1

-- Find the Fire remote
local FireRemote
local function findFireRemote()
    for i = 1, 10 do  -- Try for 10 seconds
        FireRemote = ReplicatedStorage:FindFirstChild("Gun")
        if FireRemote then
            FireRemote = FireRemote:FindFirstChild("Remotes")
            if FireRemote then
                FireRemote = FireRemote:FindFirstChild("Fire")
                if FireRemote then
                    print("Found Fire remote:", FireRemote:GetFullName())
                    return true
                end
            end
        end
        wait(1)
    end
    return false
end

if not findFireRemote() then
    error("Could not find Fire remote")
end

function findTarget()
    if not LocalPlayer.Character then return nil end
    
    local bestTarget = nil
    local closestDistance = math.huge
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
            local head = player.Character:FindFirstChild("Head")
            
            if humanoid and humanoidRootPart and head and humanoid.Health > 0 then
                -- Team check
                if TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                    continue
                end
                
                -- Visibility check
                if VisibleCheck then
                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
                    
                    local direction = (head.Position - Camera.CFrame.Position)
                    local distance = direction.Magnitude
                    local raycastResult = workspace:Raycast(Camera.CFrame.Position, direction.Unit * distance, raycastParams)
                    
                    if raycastResult then
                        local hitPart = raycastResult.Instance
                        if not hitPart:IsDescendantOf(player.Character) then
                            continue  -- Something is blocking the view
                        end
                    end
                end
                
                -- Calculate screen position
                local vector, onScreen = Camera:WorldToViewportPoint(head.Position)
                
                if onScreen then
                    local screenPos = Vector2.new(vector.X, vector.Y)
                    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                    local distance = (screenPos - center).Magnitude
                    
                    -- Check if within FOV circle
                    if distance <= FOVRadius and distance < closestDistance then
                        closestDistance = distance
                        bestTarget = head
                    end
                end
            end
        end
    end
    
    return bestTarget
end

-- Hook the __namecall metamethod to intercept remote calls
local originalNamecall
originalNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if SilentAimEnabled and self == FireRemote and method == "FireServer" then
        local buff = args[1]
        
        -- Check if it's a buffer
        if type(buff) == "userdata" and typeof(buff) == "buffer" then
            if buffer.len(buff) >= 28 then  -- Make sure buffer is large enough
                -- Find target for silent aim
                local target = findTarget()
                if target then
                    -- Read the origin (first 12 bytes: 3 float32 values)
                    local originX = buffer.readf32(buff, 0)
                    local originY = buffer.readf32(buff, 4)
                    local originZ = buffer.readf32(buff, 8)
                    local origin = Vector3.new(originX, originY, originZ)
                    
                    -- Calculate new direction towards target
                    local newDirection = (target.Position - origin).Unit
                    
                    -- Create a new buffer with modified direction
                    local newBuffer = buffer.create(buffer.len(buff))
                    
                    -- Copy all data
                    for i = 0, buffer.len(buff) - 1 do
                        local byte = buffer.readu8(buff, i)
                        buffer.writeu8(newBuffer, i, byte)
                    end
                    
                    -- Write the new direction (positions 16-28)
                    buffer.writef32(newBuffer, 16, newDirection.X)
                    buffer.writef32(newBuffer, 20, newDirection.Y)
                    buffer.writef32(newBuffer, 24, newDirection.Z)
                    
                    -- Replace the buffer in args
                    args[1] = newBuffer
                    
                    print("Silent Aim: Redirecting bullet to target")
                    
                    -- Call the original function with modified args
                    return originalNamecall(self, newBuffer)
                end
            end
        end
    end
    
    return originalNamecall(self, ...)
end)

print("Successfully hooked __namecall metamethod")

-- Update FOV circle position
RunService.RenderStepped:Connect(function()
    if not Camera then return end
    
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Visible = FOVCircleEnabled

    local target = findTarget()
    if target and FOVCircleEnabled then
        local pos = Camera:WorldToViewportPoint(target.Position)
        FOVTracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        FOVTracer.To = Vector2.new(pos.X, pos.Y)
        FOVTracer.Visible = true
    else
        FOVTracer.Visible = false
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.RightBracket then
        SilentAimEnabled = not SilentAimEnabled
        print("Silent Aim: " .. (SilentAimEnabled and "Enabled" or "Disabled"))
    elseif input.KeyCode == Enum.KeyCode.LeftBracket then
        FOVCircleEnabled = not FOVCircleEnabled
        FOVCircle.Visible = FOVCircleEnabled
        print("FOV Circle: " .. (FOVCircleEnabled and "Enabled" or "Disabled"))
    end
end)

-- Clean up when script is stopped
local function cleanup()
    if FOVCircle then
        pcall(function() FOVCircle:Remove() end)
    end
    if FOVTracer then
        pcall(function() FOVTracer:Remove() end)
    end
    
    -- Restore original namecall
    if originalNamecall then
        hookmetamethod(game, "__namecall", originalNamecall)
    end
end

game:GetService("LogService").MessageOut:Connect(function(message, messageType)
    if messageType == Enum.MessageType.MessageWarning and message:find("Script timeout") then
        cleanup()
    end
end)