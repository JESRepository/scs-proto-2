extends Node

signal host_created()

enum LobbyType {
	PUBLIC,
	CODE_ONLY,
	FRIENDS_ONLY,
	PRIVATE,
	OFFLINE,
}
var lobbies : Dictionary[LobbyType, Steam.LobbyType] = {
	LobbyType.PUBLIC:Steam.LobbyType.LOBBY_TYPE_PUBLIC,
	LobbyType.CODE_ONLY:Steam.LobbyType.LOBBY_TYPE_PUBLIC,
	LobbyType.FRIENDS_ONLY:Steam.LobbyType.LOBBY_TYPE_FRIENDS_ONLY,
	LobbyType.PRIVATE:Steam.LobbyType.LOBBY_TYPE_PRIVATE,
	LobbyType.OFFLINE:Steam.LobbyType.LOBBY_TYPE_PRIVATE,
}

var peer: SteamMultiplayerPeer


func _ready() -> void:
	# we do this to use Steam's relay network, so we don't have to port forward
	Steam.initRelayNetworkAccess()
	connect_steam_signals()


func _process(_delta: float) -> void:
	Steam.run_callbacks()


func host_lobby(type: LobbyType, max_player_count: int) -> void:
	# creates a lobby based on what type and player count we pass in
	print("creating lobby")
	Steam.createLobby(lobbies[type], max_player_count)
	print("created lobby")


func connect_steam_signals() -> void:
	if not Steam.lobby_created.is_connected(_on_lobby_created):
		Steam.lobby_created.connect(_on_lobby_created)
	if not Steam.lobby_joined.is_connected(_on_lobby_joined):
		Steam.lobby_joined.connect(_on_lobby_joined)
	if not Steam.join_requested.is_connected(_on_join_requested):
		Steam.join_requested.connect(_on_join_requested)


@rpc("any_peer", "call_local", "reliable")
func rpc_message(peer_id: int, message: String) -> void:
	print(str(peer_id) + " says: " + str(message))


func _on_lobby_created(connect_id: int, _lobby_id: int) -> void:
	if connect_id == Steam.RESULT_OK:
		peer = SteamMultiplayerPeer.new()
		# makes all communication happen thru host
		peer.server_relay = true
		# creates client on host's computer
		peer.create_host()
		# this tells godot we're using Steam API
		multiplayer.multiplayer_peer = peer
		host_created.emit()


func _on_lobby_joined(lobby_id: int, _permissions: int, _locked: int, response: int) -> void:
	if response == Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS:
		# check to see if we are host
		print("connected to lobby")
		if Steam.getLobbyOwner(lobby_id) == Steam.getSteamID():
			return
		peer = SteamMultiplayerPeer.new()
		# makes all communication happen thru host
		peer.server_relay = true
		peer.create_client(Steam.getLobbyOwner(lobby_id))
		# sets peer and tells godot we're using SteamAPI
		multiplayer.multiplayer_peer = peer


#Called when joining from Steam interface
func _on_join_requested(lobby_id: int, _steam_id: int) -> void:
	Steam.joinLobby(lobby_id)
