local BoardTypes = require(script.Parent.BoardTypes)

type MatchParticipant = {
	Team:BoardTypes.team,
}

export type Match = {
	Id:string,
	Players:{[number]:MatchParticipant}, --key is UserId
	Rules:BoardTypes.Rules,
	MoveHistory:{string}
}

return nil