local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunModule = require(ReplicatedStorage.Gun.Scripts.GunBase)

hookfunction(GunModule.canFire, function(self, ...)
    return true
end)