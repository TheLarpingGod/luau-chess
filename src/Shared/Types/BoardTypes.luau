export type team = string|"w"|"b"--|"B"|"r" -- white, black, Blue, red

export type PieceName = string|"p"|"n"|"b"|"r"|"q"|"k"

export type Piece = {
	id:number,
	name:PieceName,
	pos:number,
	team:team
}

export type Rules = {
	Players:number,
	NoTurns:boolean?,
	EnPassantForced:boolean?,
}

export type MoveName = boolean  -- true = common move 
	| number -- pos
	| "longP"
	| "0-0"
	| "0-0-0"

export type BoardShared = {
	piecesId:{[number]:Piece},
	piecesPos:{[number]:Piece},
	occ:{team | false},
	
	turn:string,
	castling:{[team]:{k:boolean, q:boolean}},
	enPassant:number?,
	totalMoves:number,
	size:vector,
	
	halfmoveClock:number?,
	
	ChangePiecePos:(self:BoardShared, piece:Piece, target:number) -> (),
	RemovePiece:(self:BoardShared, id:number) -> (),
	GetLegalMoves:(
		self:BoardShared,
		id:number,
		rules:Rules,
		outPos:{number}?,
		outTypes:{MoveName}?
	) -> ({number}, {MoveName}, number),
	GetNextTurn:(self:BoardShared, teamCount:number) -> string,
	DoMove:(self:BoardShared, piece:Piece, target:number, moveName:MoveName) -> ()
}

return nil