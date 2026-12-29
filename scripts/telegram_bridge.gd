extends Node
signal identity_ready(player_info: Dictionary)
signal score_submitted(success: bool, message: String)
signal leaderboard_loaded(entries: Array)
var is_telegram_env: bool = false
var telegram_user: Dictionary = { }
var leaderboard_endpoint: String = ""
func _ready() -> void:
	init_telegram()
func init_telegram() -> void:
	if not OS.has_feature("web"):
		is_telegram_env = false
		return
	var exists = JavaScriptBridge.eval("typeof window !== 'undefined' && typeof window.Telegram !== 'undefined' && typeof window.Telegram.WebApp !== 'undefined'", true)
	if exists == true:
		is_telegram_env = true
		JavaScriptBridge.eval("window.Telegram.WebApp.ready(); window.Telegram.WebApp.expand();", true)
		var raw_user = JavaScriptBridge.eval("JSON.stringify(window.Telegram.WebApp.initDataUnsafe && window.Telegram.WebApp.initDataUnsafe.user ? window.Telegram.WebApp.initDataUnsafe.user : {})", true)
		if typeof(raw_user) == TYPE_STRING and raw_user != "":
			var parsed = JSON.parse_string(raw_user)
			if typeof(parsed) == TYPE_DICTIONARY and not parsed.is_empty():
				telegram_user = parsed
				identity_ready.emit(telegram_user)
func is_telegram_active() -> bool:
	return is_telegram_env
func get_player_identity() -> Dictionary:
	if is_telegram_env and not telegram_user.is_empty():
		return { "source": "telegram", "id": str(telegram_user.get("id", "")), "name": str(telegram_user.get("first_name", "Racer")), "username": str(telegram_user.get("username", "")), }
	return { "source": "local", "id": "local_player", "name": GameState.CHARACTERS.get(GameState.selected_character, { }).get("name", "LACHU"), "username": "", }
func trigger_haptic(style: String = "light") -> void:
	if is_telegram_env:
		var js: = "try{window.Telegram.WebApp.HapticFeedback.impactOccurred('%s');}catch(e){}" % style
		JavaScriptBridge.eval(js, true)
func submit_score(track_index: int, race_time: float, coins: int, crystals: int) -> void:
	if leaderboard_endpoint.is_empty():
		score_submitted.emit(false, "Score stored locally (no leaderboard API configured).")
		return
	var payload: = { "player": get_player_identity(), "track_index": track_index, "race_time": race_time, "coins": coins, "crystals": crystals, }
	var http: = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _headers: PackedStringArray, _body: PackedByteArray):
		var ok: = code >= 200 and code < 300
		score_submitted.emit(ok, "Submitted" if ok else "HTTP %d" % code)
		http.queue_free())
	var err: = http.request(leaderboard_endpoint + "/scores", ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free()
		score_submitted.emit(false, "Request error %d" % err)
func fetch_leaderboard(track_index: int) -> void:
	if leaderboard_endpoint.is_empty():
		leaderboard_loaded.emit([])
		return
	var http: = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		if code >= 200 and code < 300:
			var parsed = JSON.parse_string(body.get_string_from_utf8())
			if typeof(parsed) == TYPE_ARRAY:
				leaderboard_loaded.emit(parsed)
			else:
				leaderboard_loaded.emit([])
		else:
			leaderboard_loaded.emit([])
		http.queue_free())
	var err: = http.request("%s/leaderboard?track=%d" % [leaderboard_endpoint, track_index])
	if err != OK:
		http.queue_free()
		leaderboard_loaded.emit([])
