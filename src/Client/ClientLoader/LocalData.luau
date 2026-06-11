local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ClientTypes = require(script.Parent.ClientTypes)
local Data = require(ReplicatedStorage.Types.Data)

return {
    PlrData = {} :: Data.PlayerData,
    Matches = {} :: {[string]:ClientTypes.Match },
    ActiveMatchId = nil :: string?
}