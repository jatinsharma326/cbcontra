local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)

local AudioService = {}

function AudioService.PlayAt(position, soundKey, volume)
    local id = Constants.SOUND_IDS[soundKey]
    if not id then
        return
    end

    local sound = Instance.new("Sound")
    sound.SoundId = id
    sound.Volume = volume or 0.5
    sound.RollOffMode = Enum.RollOffMode.Linear
    sound.RollOffMinDistance = 10
    sound.RollOffMaxDistance = 160
    sound.PlayOnRemove = true

    local attachment = Instance.new("Attachment")
    attachment.WorldPosition = position
    attachment.Parent = workspace.Terrain
    sound.Parent = attachment
    sound:Play()
    task.delay(sound.TimeLength > 0 and sound.TimeLength or 1.5, function()
        attachment:Destroy()
    end)
end

function AudioService.PlayGlobal(soundKey, volume)
    local id = Constants.SOUND_IDS[soundKey]
    if not id then
        return
    end

    local sound = Instance.new("Sound")
    sound.SoundId = id
    sound.Volume = volume or 0.6
    sound.Parent = SoundService
    sound:Play()
    task.delay(sound.TimeLength > 0 and sound.TimeLength or 2, function()
        sound:Destroy()
    end)
end

return AudioService
