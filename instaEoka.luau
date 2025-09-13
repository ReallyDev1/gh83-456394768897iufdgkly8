local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunModule = require(ReplicatedStorage.Gun.Scripts.GunClient)
local EokaClient = require(ReplicatedStorage.EokaFolder.Scripts.EokaClient)

local old = EokaClient.startFiring
hookfunction(EokaClient.startFiring, function(self)
    if self.CurrentAmmo > 0 then
        GunModule.startFiring(self)
    end
end)
task.wait(10)
EokaClient.startFiring = old