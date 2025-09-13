    --// Services
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")

    --// Player Info
    local player = Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    local rootPart = character:WaitForChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera

    local cameraOffset = Vector3.new(0, 5, 12) -- Camera distance from player
    local cameraAngle = Vector2.new(0, 0) -- X (yaw), Y (pitch)
    local mouseSensitivity = 0.5
    local isShiftLockEnabled = false

    local inputConnections = {}
    local characterAddedConnection
    local humanoidDiedConnection

    local function cleanupShiftLock()
        -- Reset camera settings
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        camera.CameraType = Enum.CameraType.Custom
        
        -- Disconnect temporary shiftlock connections
        for _, connection in ipairs(inputConnections) do
            connection:Disconnect()
        end
        inputConnections = {}
    end

    local function onMouseMoved(input)
        if not isShiftLockEnabled or not character or input.UserInputType ~= Enum.UserInputType.MouseMovement then 
            return
        end
        
        local mouseDelta = input.Delta
        
        -- Update camera angles (X for yaw, Y for pitch)
        cameraAngle = cameraAngle + Vector2.new(
            math.rad(-mouseDelta.X * mouseSensitivity), 
            math.rad(mouseDelta.Y * mouseSensitivity)
        )
        
        -- Clamp pitch to prevent over-rotation
        cameraAngle = Vector2.new(
            cameraAngle.X,
            math.clamp(cameraAngle.Y, math.rad(-70), math.rad(70)) -- Limit up/down rotation
        )
    end

    local function toggleShiftLock()
        if not character or not humanoid or humanoid.Health <= 0 then return end
        
        isShiftLockEnabled = not isShiftLockEnabled
        
        if isShiftLockEnabled then
            print("Shiftlock Enabled")
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
            
            -- Reconnect mouse movement handler
            table.insert(inputConnections, UserInputService.InputChanged:Connect(onMouseMoved))
        else
            print("Shiftlock Disabled")
            cleanupShiftLock()
        end
    end

    local function updateShiftLock()
        if not isShiftLockEnabled or not character or not rootPart or not humanoid or humanoid.Health <= 0 then
            return
        end

        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        humanoid.AutoRotate = true
        
        -- Calculate camera position and orientation
        local cameraCFrame = CFrame.new(rootPart.Position) * 
                            CFrame.Angles(0, cameraAngle.X, 0) * 
                            CFrame.Angles(-cameraAngle.Y, 0, 0) * 
                            CFrame.new(cameraOffset)
        
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = cameraCFrame
        
        -- Rotate character to face camera direction
        rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, cameraAngle.X, 0)
    end

    --// Handle character respawn
    local function handleCharacterAdded(newCharacter)
        character = newCharacter
        humanoid = newCharacter:WaitForChild("Humanoid")
        rootPart = newCharacter:WaitForChild("HumanoidRootPart")
        cameraAngle = Vector2.new(0, 0)  -- Reset camera angle
        
        -- Reconnect death event
        if humanoidDiedConnection then
            humanoidDiedConnection:Disconnect()
        end
        humanoidDiedConnection = humanoid.Died:Connect(function()
            cleanupShiftLock()
            isShiftLockEnabled = false
        end)
        
        -- Re-enable shift lock if it was active
        if isShiftLockEnabled then
            task.wait(0.5)  -- Wait for character to settle
            toggleShiftLock()
        end
    end
    
    --// Input Handlers

    local function onKeyPress(input, gameProcessed)
        if input.KeyCode == Enum.KeyCode.L and not gameProcessed then
            toggleShiftLock()
        end
    end

    --// Initialize
    local function init()
        -- Clean up any existing connections
        cleanupShiftLock()
        
        -- Set up permanent connections
        table.insert(inputConnections, UserInputService.InputBegan:Connect(onMouseMoved))
        
        UserInputService.InputBegan:Connect(onKeyPress)
        RunService.RenderStepped:Connect(updateShiftLock)

        -- Set up character events
        if characterAddedConnection then
            characterAddedConnection:Disconnect()
        end
        characterAddedConnection = player.CharacterAdded:Connect(handleCharacterAdded)
        
        -- Set up death detection
        if humanoidDiedConnection then
            humanoidDiedConnection:Disconnect()
        end
        humanoidDiedConnection = humanoid.Died:Connect(function()
            cleanupShiftLock()
            isShiftLockEnabled = false
        end)
    end

    -- Initial setup
    init()