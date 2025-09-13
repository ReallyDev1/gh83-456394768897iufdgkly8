local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Camera = Workspace.CurrentCamera
local lPlr = Players.LocalPlayer

local GetMouseLocation = UserInputService.GetMouseLocation

getgenv().ESPEnabled = true
getgenv().TeamCheck = false
getgenv().TracersEnabled = true -- New tracer toggle
getgenv().TracerOrigin = "Bottom" -- "Bottom", "Middle", or "Mouse"
getgenv().MAX_DISTANCE = 2500
getgenv().TargetTracer = true

-- Settings
local HEALTH_BAR_WIDTH = 3
local HEALTH_BAR_OFFSET = 8
local BOX_THICKNESS = 1
local BOX_TRANSPARENCY = 0.5
local TRACER_THICKNESS = 1 -- New tracer setting

local activeESP = {}

local function initESP(plr)
    if plr == lPlr then return end
    if activeESP[plr] then return end
    activeESP[plr] = true

    local charAddedConnection
    local characterRemovingConnection
    local renderConnection
    
    -- Drawing objects
    local drawings = {
        bones = {
            Head = Drawing.new("Line"),
            RightArm = Drawing.new("Line"),
            LeftArm = Drawing.new("Line"),
            RightLeg = Drawing.new("Line"),
            LeftLeg = Drawing.new("Line")
        },
        info = {
            NameDistance = Drawing.new("Text"),
            Tool = Drawing.new("Text")
        },
        healthBar = {
            Background = Drawing.new("Line"),
            Foreground = Drawing.new("Line")
        },
        box = {
            Top = Drawing.new("Line"),
            Bottom = Drawing.new("Line"),
            Left = Drawing.new("Line"),
            Right = Drawing.new("Line"),
            Fill = Drawing.new("Quad")
        },
        tracer = Drawing.new("Line") -- New tracer drawing
    }

    -- Initialize all drawings
    for _, line in pairs(drawings.bones) do
        line.Visible = false
        line.Color = Color3.fromRGB(255, 255, 255)
        line.Thickness = 1
        line.Transparency = 1
    end

    for _, text in pairs(drawings.info) do
        text.Visible = false
        text.Center = true
        text.Size = 16
        text.Color = Color3.fromRGB(255, 255, 255)
        text.Font = 2
        text.Outline = true
        text.Transparency = 1
    end

    -- Health bar setup
    drawings.healthBar.Background.Visible = false
    drawings.healthBar.Background.Color = Color3.fromRGB(50, 50, 50)
    drawings.healthBar.Background.Thickness = HEALTH_BAR_WIDTH
    drawings.healthBar.Background.Transparency = 1

    drawings.healthBar.Foreground.Visible = false
    drawings.healthBar.Foreground.Color = Color3.fromRGB(0, 255, 0)
    drawings.healthBar.Foreground.Thickness = HEALTH_BAR_WIDTH
    drawings.healthBar.Foreground.Transparency = 1

    -- Box setup
    for _, line in pairs(drawings.box) do
        if line == drawings.box.Fill then
            line.Visible = false
            line.Color = Color3.fromRGB(30, 30, 30)
            line.Transparency = BOX_TRANSPARENCY
            line.Filled = true
            line.Thickness = 1
        else
            line.Visible = false
            line.Color = Color3.fromRGB(255, 255, 255)
            line.Thickness = BOX_THICKNESS
            line.Transparency = 1
        end
    end

    -- Tracer setup
    drawings.tracer.Visible = false
    drawings.tracer.Color = Color3.fromRGB(255, 255, 255)
    drawings.tracer.Thickness = TRACER_THICKNESS
    drawings.tracer.Transparency = 1

    local function disable()
        for _, element in pairs(drawings) do
            if typeof(element) == "table" then
                for _, drawing in pairs(element) do
                    drawing.Visible = false
                end
            else
                element.Visible = false
            end
        end
    end

    local function cleanup()
        disable()
        for _, element in pairs(drawings) do
            if typeof(element) == "table" then
                for _, drawing in pairs(element) do
                    drawing:Remove()
                end
            else
                element:Remove()
            end
        end
        
        if renderConnection then renderConnection:Disconnect() end
        if charAddedConnection then charAddedConnection:Disconnect() end
        if characterRemovingConnection then characterRemovingConnection:Disconnect() end
        
        activeESP[plr] = nil
    end

    local function getPlayerTool(character)
        if not character then return "None" end
        local tool = character:FindFirstChildOfClass("Tool")
        return tool and tool.Name or "None"
    end

    local function getTracerOrigin()
        if getgenv().TracerOrigin == "Middle" then
            return Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        elseif getgenv().TracerOrigin == "Mouse" then
            local mouse = lPlr:GetMouse()
            return Vector2.new(mouse.X, mouse.Y)
        else -- "Bottom"
            return Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
        end
    end

    local function updateESP(char)
        if renderConnection then renderConnection:Disconnect() end
        
        renderConnection = RunService.RenderStepped:Connect(function()
            if not getgenv().ESPEnabled then
                disable()
                return
            end

            if getgenv().TeamCheck and plr.Team == lPlr.Team then
                disable()
                return
            end

            if not plr or not plr.Parent then
                cleanup()
                return
            end

            char = char or plr.Character
            if not char then
                disable()
                return
            end

            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if not humanoid then
                disable()
                return
            end

            local rootPart = char:FindFirstChild("HumanoidRootPart")
            if not rootPart then
                disable()
                return
            end

            local head = char:FindFirstChild("Head")
            local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
            local rightArm = char:FindFirstChild("Right Arm") or char:FindFirstChild("RightUpperArm")
            local leftArm = char:FindFirstChild("Left Arm") or char:FindFirstChild("LeftUpperArm")
            local rightLeg = char:FindFirstChild("Right Leg") or char:FindFirstChild("RightUpperLeg")
            local leftLeg = char:FindFirstChild("Left Leg") or char:FindFirstChild("LeftUpperLeg")

            if not head or not torso or not rightArm or not leftArm or not rightLeg or not leftLeg then
                disable()
                return
            end

            local rootPos, rootOnScreen = Camera:WorldToViewportPoint(rootPart.Position)
            if not rootOnScreen then
                disable()
                return
            end

            local distance = (rootPart.Position - Camera.CFrame.Position).Magnitude
            if distance > getgenv().MAX_DISTANCE then
                disable()
                return
            end

            -- Calculate positions
            local torsoPos = Camera:WorldToViewportPoint(torso.Position)
            local headPos = Camera:WorldToViewportPoint(head.Position)
            local rightArmPos = Camera:WorldToViewportPoint(rightArm.Position)
            local leftArmPos = Camera:WorldToViewportPoint(leftArm.Position)
            local rightLegPos = Camera:WorldToViewportPoint(rightLeg.Position)
            local leftLegPos = Camera:WorldToViewportPoint(leftLeg.Position)

            -- Update bones
            drawings.bones.Head.From = Vector2.new(torsoPos.X, torsoPos.Y)
            drawings.bones.Head.To = Vector2.new(headPos.X, headPos.Y)
            drawings.bones.RightArm.From = Vector2.new(torsoPos.X, torsoPos.Y)
            drawings.bones.RightArm.To = Vector2.new(rightArmPos.X, rightArmPos.Y)
            drawings.bones.LeftArm.From = Vector2.new(torsoPos.X, torsoPos.Y)
            drawings.bones.LeftArm.To = Vector2.new(leftArmPos.X, leftArmPos.Y)
            drawings.bones.RightLeg.From = Vector2.new(torsoPos.X, torsoPos.Y)
            drawings.bones.RightLeg.To = Vector2.new(rightLegPos.X, rightLegPos.Y)
            drawings.bones.LeftLeg.From = Vector2.new(torsoPos.X, torsoPos.Y)
            drawings.bones.LeftLeg.To = Vector2.new(leftLegPos.X, leftLegPos.Y)

            -- Update info labels
            local toolName = getPlayerTool(char)
            drawings.info.NameDistance.Text = string.format("%s | %d studs", plr.DisplayName, math.floor(distance))
            drawings.info.Tool.Text = "["..toolName.."]"
            
            -- Position labels
            drawings.info.NameDistance.Position = Vector2.new(headPos.X, headPos.Y - 30)
            drawings.info.Tool.Position = Vector2.new(rootPos.X, rootPos.Y + 20)

            -- Calculate box dimensions
            local boxTop = headPos.Y
            local boxBottom = math.max(leftLegPos.Y, rightLegPos.Y)
            local boxHeight = boxBottom - boxTop
            local boxWidth = boxHeight * 0.65
            local boxLeft = rootPos.X - boxWidth/2
            local boxRight = rootPos.X + boxWidth/2

            -- Update full box
            drawings.box.Top.From = Vector2.new(boxLeft, boxTop)
            drawings.box.Top.To = Vector2.new(boxRight, boxTop)
            drawings.box.Top.Visible = true
            
            drawings.box.Bottom.From = Vector2.new(boxLeft, boxBottom)
            drawings.box.Bottom.To = Vector2.new(boxRight, boxBottom)
            drawings.box.Bottom.Visible = true
            
            drawings.box.Left.From = Vector2.new(boxLeft, boxTop)
            drawings.box.Left.To = Vector2.new(boxLeft, boxBottom)
            drawings.box.Left.Visible = true
            
            drawings.box.Right.From = Vector2.new(boxRight, boxTop)
            drawings.box.Right.To = Vector2.new(boxRight, boxBottom)
            drawings.box.Right.Visible = true
            
            drawings.box.Fill.PointA = Vector2.new(boxLeft, boxTop)
            drawings.box.Fill.PointB = Vector2.new(boxRight, boxTop)
            drawings.box.Fill.PointC = Vector2.new(boxRight, boxBottom)
            drawings.box.Fill.PointD = Vector2.new(boxLeft, boxBottom)
            drawings.box.Fill.Visible = true

            -- Update health bar
            local healthPercent = humanoid.Health / humanoid.MaxHealth
            local healthBarHeight = boxHeight
            local healthBarTop = boxTop
            local healthBarLeft = boxLeft - HEALTH_BAR_OFFSET
            
            drawings.healthBar.Background.From = Vector2.new(healthBarLeft, healthBarTop)
            drawings.healthBar.Background.To = Vector2.new(healthBarLeft, healthBarTop + healthBarHeight)
            drawings.healthBar.Background.Visible = true
            
            local healthBarFillHeight = healthBarHeight * healthPercent
            drawings.healthBar.Foreground.From = Vector2.new(healthBarLeft, healthBarTop + (healthBarHeight - healthBarFillHeight))
            drawings.healthBar.Foreground.To = Vector2.new(healthBarLeft, healthBarTop + healthBarHeight)
            drawings.healthBar.Foreground.Visible = true
            
            -- Change health bar color based on health
            if healthPercent > 0.6 then
                drawings.healthBar.Foreground.Color = Color3.fromRGB(0, 255, 0)
            elseif healthPercent > 0.3 then
                drawings.healthBar.Foreground.Color = Color3.fromRGB(255, 255, 0)
            else
                drawings.healthBar.Foreground.Color = Color3.fromRGB(255, 0, 0)
            end

            -- Update tracer
            if getgenv().TracersEnabled then
                local origin = getTracerOrigin()
                drawings.tracer.From = origin
                drawings.tracer.To = Vector2.new(rootPos.X, rootPos.Y)
                drawings.tracer.Visible = true
            else
                drawings.tracer.Visible = false
            end

            -- Set colors based on team
            local espColor = Color3.fromRGB(255, 255, 255)
            local fillColor = Color3.fromRGB(30, 30, 30)
            if getgenv().TeamCheck and lPlr.Team == plr.Team then
                espColor = Color3.fromRGB(0, 110, 255)
                fillColor = Color3.fromRGB(0, 30, 80)
            end
            
            for _, line in pairs(drawings.bones) do
                line.Color = espColor
                line.Visible = true
            end
            
            for _, text in pairs(drawings.info) do
                text.Color = espColor
                text.Visible = true
            end
            
            for name, line in pairs(drawings.box) do
                if name ~= "Fill" then
                    line.Color = espColor
                    line.Visible = true
                else
                    line.Color = fillColor
                    line.Visible = true
                end
            end
            
            drawings.tracer.Color = espColor
        end)
    end

    -- Event connections
    charAddedConnection = plr.CharacterAdded:Connect(updateESP)
    characterRemovingConnection = plr.CharacterRemoving:Connect(disable)
    
    if plr.Character then
        updateESP(plr.Character)
    end

    Players.PlayerRemoving:Connect(function(player)
        if player == plr then
            cleanup()
        end
    end)
end

-- Initialize ESP for all players
for _, v in pairs(Players:GetPlayers()) do
    if v ~= lPlr then
        coroutine.wrap(initESP)(v)
    end
end

Players.PlayerAdded:Connect(function(plr)
    coroutine.wrap(initESP)(plr)
end)
