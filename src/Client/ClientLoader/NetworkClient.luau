--!strict
local FireServer = Instance.new("RemoteEvent").FireServer
local FireServer_U = Instance.new("UnreliableRemoteEvent").FireServer

local NetworkClient = {}

local Packets = {} :: {[string]: BaseRemoteEvent}

function NetworkClient.Start(remotes:{[string]:BaseRemoteEvent})
	for name, remote in remotes do
		Packets[name] = remote
	end
end

function NetworkClient.BindToPacket(PacketName:string, func:(...any) -> ()):RBXScriptConnection
	local Remote = Packets[PacketName] :: RemoteEvent
	if not Remote then error(`Packet with the name of {PacketName} is not valid, consider registering it first (from server side).`, 0) end

	return Remote.OnClientEvent:Connect(func)
end

--For through Default Packets
function NetworkClient.FireServer(PacketName:string, ...:any)
	FireServer(Packets[PacketName] :: RemoteEvent, ...)
end

--For through Unreliable Packets
function NetworkClient.FireServer_U(PacketName:string, ...:any)
	FireServer_U(Packets[PacketName] :: UnreliableRemoteEvent, ...)
end


return NetworkClient