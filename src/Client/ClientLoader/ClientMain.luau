--!strict
--local Players = game:GetService("Players")

local Client = script.Parent
--local plr = Players.LocalPlayer

local NetworkClient = require(Client.NetworkClient)
local MatchClient = require(Client.MatchClient)

NetworkClient.BindToPacket("Match", MatchClient.fromServerData)

NetworkClient.BindToPacket("Move", MatchClient.OnMove)

NetworkClient.BindToPacket("RemovePiece", MatchClient.RemovePiece)

NetworkClient.BindToPacket("EndMatch", MatchClient.EndMatch)

require(Client.Controls)
return nil