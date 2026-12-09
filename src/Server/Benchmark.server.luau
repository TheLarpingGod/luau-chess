--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local BoardTypes = require(ReplicatedStorage.Types.BoardTypes)
local BoardServer = require(ServerStorage.Services.BoardServer)

local ENABLED = false
local ITERATIONS = 1_000_000
local BENCHMARK_FEN = "rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2"

local clock = os.clock

local function findPieceId(board: typeof(BoardServer.fromFEN("")), team: BoardTypes.team, name: BoardTypes.PieceName, rank: number?): number?
	for id, piece in board.piecesId do
		if piece.team == team and piece.name == name then
			if not rank or piece.pos % 65536 == rank then
				return id
			end
		end
	end
	return nil
end

local function benchmarkPiece(label: string, board: typeof(BoardServer.fromFEN("")), getLegalMoves: typeof(board.GetLegalMoves), pieceId: number, rules: BoardTypes.Rules)
	local startTime = clock()
	for _ = 1, ITERATIONS do
		getLegalMoves(board, pieceId, rules)
	end
	local elapsed = clock() - startTime
	local opsPerSec = if elapsed > 0 then math.round(ITERATIONS / elapsed) else 0
	print(string.format("[Benchmark] %s: %d iterations in %.4fs (%d ops/sec)", label, ITERATIONS, elapsed, opsPerSec))
end

local function runBenchmark()
	local board = BoardServer.fromFEN(BENCHMARK_FEN)
	local GetLegalMoves = board.GetLegalMoves
	local rules: BoardTypes.Rules = { Players = 2 }

	local pawnId = findPieceId(board, "w", "p", 2)
	local queenId = findPieceId(board, "w", "q")
	if not pawnId or not queenId then
		error("Benchmark pieces not found in FEN")
	end

	benchmarkPiece("Pawn", board, GetLegalMoves, pawnId, rules)
	benchmarkPiece("Queen", board, GetLegalMoves, queenId, rules)
end

if ENABLED then
	task.wait(3)
	runBenchmark()
end
