--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--local MAX_BUFFER_SIZE = ReplicatedStorage.Services.Serializer:GetAttribute("MAX_BUFFER_SIZE")

local RegisteredPacketsRemotesFolder = Instance.new("Folder")
local RegisteredPacketsRemotes = {} :: {[string]:BaseRemoteEvent}

local FireClient: (self:RemoteEvent, player:Player, ...any) -> ()
local FireAllClients: (self:RemoteEvent, ...any) -> ()

do
	local _TempRemote = Instance.new("RemoteEvent")
	FireClient = _TempRemote.FireClient
	FireAllClients = _TempRemote.FireAllClients
end

local started = false

local NetworkServer = {}

--[[
Registers a new Packet.

<em>tip:</em> Add prefix "U_" to make packet unreliable.

<strong>Note: All packets should be registered before NetworkServer.Start() gets called]]
function NetworkServer.RegisterPacket<T>(name:string)
	if started then error("All packets should be registered before NetworkServer.Start() gets called", 0) end
	
	local remote:BaseRemoteEvent = if name:sub(1,2) == "U_" then Instance.new("UnreliableRemoteEvent") else Instance.new("RemoteEvent")
	remote.Name = name
	
	RegisteredPacketsRemotes[name] = remote
	
	remote.Parent = RegisteredPacketsRemotesFolder
end

function NetworkServer.BindToPacket(PacketName:string, func:(Player:Player, ...any) -> ()):RBXScriptConnection
	local Remote = RegisteredPacketsRemotesFolder:FindFirstChild(PacketName) :: RemoteEvent
	if not Remote then error(`Packet with the name of {PacketName} is not valid, consider registering it first`, 0) end

	return Remote.OnServerEvent:Connect(func)
end

--[[
@return A table of pairs where key is name of a packet and value is types of this packet

<strong>Note: Should be called only after every Packet has been registered
]]
function NetworkServer.Start()
	if started then	error("NetworkServer Module is already running", 0) end
	
	started = true
	table.freeze(RegisteredPacketsRemotes)

	local a = {}
	for name in RegisteredPacketsRemotes do
		a[name] = true
	end
	return table.freeze(a)
end

function NetworkServer.FireClient(PacketName:string, plr:Player, ...:any)
	FireClient(RegisteredPacketsRemotes[PacketName] :: RemoteEvent,
		plr, ...)
end

function NetworkServer.FireAllClients(PacketName:string, ...:any)
	FireAllClients(RegisteredPacketsRemotes[PacketName] :: RemoteEvent, ...)
end

function NetworkServer.FireMultipleClients(PacketName:string, plrs:{Player}, ...:any)
	local remote = RegisteredPacketsRemotes[PacketName] :: RemoteEvent
	for _, plr in plrs do FireClient(remote, plr, ...) end
end

--Main
RegisteredPacketsRemotesFolder.Name = "Packets"
RegisteredPacketsRemotesFolder.Parent = ReplicatedStorage
return NetworkServer