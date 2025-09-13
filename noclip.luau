local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

getgenv().NoclipEnabled = true

function randomString()
	local length = math.random(10,20)
	local array = {}
	for i = 1, length do
		array[i] = string.char(math.random(32, 126))
	end
	return table.concat(array)
end


local floatName = randomString()

local Noclipping = nil

local function NoclipLoop()
    if getgenv().NoclipEnabled == false then
        return
    end
	for _, child in pairs(Players.LocalPlayer.Character:GetDescendants()) do
		if child:IsA("BasePart") and child.CanCollide == true and child.Name ~= floatName then
			child.CanCollide = false
		end
	end
end
Noclipping = RunService.Stepped:Connect(NoclipLoop)