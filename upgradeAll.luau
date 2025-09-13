local Players = game:GetService("Players")

local lPlr = Players.LocalPlayer
local lChar = lPlr.Character
local lHRP = lChar:FindFirstChild("HumanoidRootPart")

local buildings = workspace.Buildings

local options = {
	["Twig"] = 1,
	["Wood"] = 2,
	["Stone"] = 3,
	["Metal"] = 4,
	["High Quality"] = 5
}

local option = "Stone"
local radius = 100

for _, v in pairs(buildings:GetChildren()) do
    if v:GetAttribute("WhoPlaced") == lPlr.Name then
        if (lHRP.Position - v.PrimaryPart.Position).Magnitude > radius then
            continue
        end
        local args = {
            v,
            options[option] or 1
        }
        game:GetService("ReplicatedStorage").Remotes.UpgradeBuild:FireServer(unpack(args))
    end
end