local ReplicatedStorage = game:GetService("ReplicatedStorage")
local recoilModule = require(ReplicatedStorage.Gun.Scripts.RecoilHandler)
local viewmodelModule = require(ReplicatedStorage.Gun.Scripts.ViewModel)

getgenv().RecoilAmount = 0

hookfunction(recoilModule.nextStep, function(self, ...)
    return nil
end)

local old = viewmodelModule.createFireOffset
hookfunction(viewmodelModule.createFireOffset, function(self, ...)
    return
end)