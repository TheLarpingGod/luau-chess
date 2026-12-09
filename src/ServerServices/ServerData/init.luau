local ServerTypes = require(script.Parent.ServerTypes)
local Template = require(script.Templates)



return {
	PlayerData = {} :: {[number]:Template.PlayerData},
	PlayerDataTemp = {} :: {[number]:Template.PlayerDataTemp},
	OngoingMatches = {} :: {[string]:ServerTypes.Match}
}