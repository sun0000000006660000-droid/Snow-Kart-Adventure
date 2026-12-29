extends Node
signal connection_state_changed(connected: bool, message: String)
signal lobby_updated(players: Array)
var server_url: String = ""
var is_connected_online: bool = false
var local_player_id: String = ""
var room_code: String = ""
var remote_players: Array = []
func _ready() -> void:
	local_player_id = "local_" + str(randi() % 999999)
func get_status_text() -> String:
	if is_connected_online:
		return "ONLINE — Room %s (%d players)" % [room_code, remote_players.size()]
	return "OFFLINE — Configure backend server URL for live multiplayer"
func connect_to_server(url: String) -> bool:
	server_url = url.strip_edges()
	if server_url.is_empty():
		is_connected_online = false
		connection_state_changed.emit(false, "No multiplayer server configured.")
		return false
	is_connected_online = false
	connection_state_changed.emit(false, "Multiplayer endpoint saved. Server handshake not yet implemented.")
	return false
func disconnect_online() -> void:
	is_connected_online = false
	remote_players.clear()
	room_code = ""
	connection_state_changed.emit(false, "Disconnected.")
func send_kart_state(_transform: Transform3D, _speed: float, _lap: int, _progress: float) -> void:
	if not is_connected_online:
		return
func request_matchmaking(_track_index: int) -> void:
	connection_state_changed.emit(false, "Online matchmaking requires a live backend server.")
