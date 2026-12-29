extends Node
const SAVE_PATH: = "user://snow_rush_save.json"
var data: Dictionary = { }
func _ready() -> void:
	load_game()
func _default_data() -> Dictionary:
	return { "version": 1, "coins": 120, "crystals": 8, "selected_character": "lachu", "selected_kart": "sun_striker", "unlocked_karts": ["sun_striker", "moon_glide"], "unlocked_paints": ["default", "sunburst", "cosmic_blue"], "unlocked_wheels": ["alpine"], "unlocked_fx": ["snow_spray"], "unlocked_tracks": 1, "kart_upgrades": { }, "kart_customization": { }, "track_records": { }, "seen_stories": [], "achievements": [], "stats": { "races_completed": 0, "races_won": 0, "total_coins_collected": 0, "total_crystals_collected": 0, "total_drifts": 0, "total_jumps": 0, "total_distance_m": 0.0, }, "daily": { "day_key": "", "races_today": 0, "coins_today": 0, "drifts_today": 0, "claimed": [], }, "settings": { "graphics_quality": 1, "sfx_volume": 0.85, "music_volume": 0.65, "muted": false, "camera_mode": 0, "touch_controls_always": true, "auto_accel": true, "control_mode": 0, "tilt_sensitivity": 1.25, "tilt_dead_zone": 0.08, "tilt_invert": false, "tilt_calibration_offset": 0.0, "speed_cap_kmh": 150, }, }
func load_game() -> void:
	data = _default_data()
	if FileAccess.file_exists(SAVE_PATH):
		var f: = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f != null:
			var text: = f.get_as_text()
			f.close()
			var parsed = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY:
				_merge_dict(data, parsed)
	_refresh_daily_if_needed()
	GameState.selected_character = str(data.get("selected_character", "lachu"))
	GameState.selected_kart = str(data.get("selected_kart", "sun_striker"))
	var settings: Dictionary = data.get("settings", { })
	GameState.graphics_quality = int(settings.get("graphics_quality", 1))
	GameState.camera_mode = clampi(int(settings.get("camera_mode", 0)), 0, 1)
	GameState.auto_accel = true
	GameState.control_mode = clampi(int(settings.get("control_mode", 0)), 0, 1)
	GameState.tilt_sensitivity = clampf(float(settings.get("tilt_sensitivity", 1.25)), 0.5, 2.5)
	GameState.tilt_dead_zone = clampf(float(settings.get("tilt_dead_zone", 0.08)), 0.02, 0.22)
	GameState.tilt_invert = bool(settings.get("tilt_invert", false))
	GameState.tilt_calibration_offset = clampf(float(settings.get("tilt_calibration_offset", 0.0)), -0.6, 0.6)
	GameState.speed_cap_kmh = clampi(int(settings.get("speed_cap_kmh", 150)), 100, 180)
func save_game() -> void:
	data["selected_character"] = GameState.selected_character
	data["selected_kart"] = GameState.selected_kart
	data["settings"]["graphics_quality"] = GameState.graphics_quality
	data["settings"]["camera_mode"] = GameState.camera_mode
	data["settings"]["auto_accel"] = true
	data["settings"]["control_mode"] = GameState.control_mode
	data["settings"]["tilt_sensitivity"] = GameState.tilt_sensitivity
	data["settings"]["tilt_dead_zone"] = GameState.tilt_dead_zone
	data["settings"]["tilt_invert"] = GameState.tilt_invert
	data["settings"]["tilt_calibration_offset"] = GameState.tilt_calibration_offset
	data["settings"]["speed_cap_kmh"] = GameState.speed_cap_kmh
	var f: = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()
func _merge_dict(target: Dictionary, source: Dictionary) -> void:
	for k in source.keys():
		if target.has(k) and typeof(target[k]) == TYPE_DICTIONARY and typeof(source[k]) == TYPE_DICTIONARY:
			_merge_dict(target[k], source[k])
		else:
			target[k] = source[k]
func _refresh_daily_if_needed() -> void:
	var dt: = Time.get_date_dict_from_system()
	var today: = "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]
	if str(data["daily"].get("day_key", "")) != today:
		data["daily"] = { "day_key": today, "races_today": 0, "coins_today": 0, "drifts_today": 0, "claimed": [], }
func get_coins() -> int:
	return int(data.get("coins", 0))
func get_crystals() -> int:
	return int(data.get("crystals", 0))
func add_currency(coins_delta: int, crystals_delta: int = 0) -> void:
	data["coins"] = max(0, get_coins() + coins_delta)
	data["crystals"] = max(0, get_crystals() + crystals_delta)
	if coins_delta > 0:
		data["stats"]["total_coins_collected"] = int(data["stats"].get("total_coins_collected", 0)) + coins_delta
		data["daily"]["coins_today"] = int(data["daily"].get("coins_today", 0)) + coins_delta
	if crystals_delta > 0:
		data["stats"]["total_crystals_collected"] = int(data["stats"].get("total_crystals_collected", 0)) + crystals_delta
	check_achievements()
	save_game()
func spend_currency(coins_cost: int, crystals_cost: int = 0) -> bool:
	if get_coins() < coins_cost or get_crystals() < crystals_cost:
		return false
	data["coins"] = get_coins() - coins_cost
	data["crystals"] = get_crystals() - crystals_cost
	save_game()
	return true
func is_kart_unlocked(kart_id: String) -> bool:
	var list: Array = data.get("unlocked_karts", [])
	return kart_id in list
func unlock_kart(kart_id: String) -> void:
	var list: Array = data.get("unlocked_karts", [])
	if not (kart_id in list):
		list.append(kart_id)
		data["unlocked_karts"] = list
		save_game()
func is_item_unlocked(bucket: String, item_id: String) -> bool:
	var list: Array = data.get(bucket, [])
	return item_id in list
func unlock_item(bucket: String, item_id: String) -> void:
	var list: Array = data.get(bucket, [])
	if not (item_id in list):
		list.append(item_id)
		data[bucket] = list
		save_game()
func get_kart_upgrades(kart_id: String) -> Dictionary:
	var all_up: Dictionary = data.get("kart_upgrades", { })
	if not all_up.has(kart_id):
		all_up[kart_id] = { "engine": 1, "accel": 1, "handling": 1, "braking": 1, "boost": 1 }
		data["kart_upgrades"] = all_up
	return all_up[kart_id]
func get_upgrade_cost(current_level: int) -> int:
	return 50 + (current_level - 1) * 55
func upgrade_kart_stat(kart_id: String, stat_key: String) -> bool:
	var up: = get_kart_upgrades(kart_id)
	var cur: = int(up.get(stat_key, 1))
	if cur >= 5:
		return false
	var cost: = get_upgrade_cost(cur)
	if not spend_currency(cost, 0):
		return false
	up[stat_key] = cur + 1
	data["kart_upgrades"][kart_id] = up
	check_achievements()
	save_game()
	return true
func get_kart_customization(kart_id: String) -> Dictionary:
	var all_c: Dictionary = data.get("kart_customization", { })
	if not all_c.has(kart_id):
		all_c[kart_id] = { "paint": "default", "wheels": "alpine", "fx": "snow_spray" }
		data["kart_customization"] = all_c
	return all_c[kart_id]
func set_kart_customization(kart_id: String, slot: String, value: String) -> void:
	var c: = get_kart_customization(kart_id)
	c[slot] = value
	data["kart_customization"][kart_id] = c
	save_game()
func get_unlocked_tracks() -> int:
	return int(data.get("unlocked_tracks", 1))
func record_race_result(track_idx: int, position: int, race_time: float, best_lap: float, coins_earned: int, crystals_earned: int, drifts: int, jumps: int, distance_m: float) -> Array:
	var key: = str(track_idx)
	var recs: Dictionary = data.get("track_records", { })
	var rec: Dictionary = recs.get(key, { "best_race": 9999.0, "best_lap": 9999.0, "best_pos": 4, "stars": 0, "best_coins": 0 })
	if race_time > 0.0 and race_time < float(rec["best_race"]):
		rec["best_race"] = race_time
	if best_lap > 0.0 and best_lap < float(rec["best_lap"]):
		rec["best_lap"] = best_lap
	if position < int(rec["best_pos"]):
		rec["best_pos"] = position
	if coins_earned > int(rec["best_coins"]):
		rec["best_coins"] = coins_earned
	var new_stars: = 1
	if position == 2:
		new_stars = 2
	elif position == 1:
		new_stars = 3
	if new_stars > int(rec["stars"]):
		rec["stars"] = new_stars
	recs[key] = rec
	data["track_records"] = recs
	if position <= 3 and track_idx + 2 > get_unlocked_tracks():
		data["unlocked_tracks"] = min(10, track_idx + 2)
	data["stats"]["races_completed"] = int(data["stats"].get("races_completed", 0)) + 1
	if position == 1:
		data["stats"]["races_won"] = int(data["stats"].get("races_won", 0)) + 1
	data["stats"]["total_drifts"] = int(data["stats"].get("total_drifts", 0)) + drifts
	data["stats"]["total_jumps"] = int(data["stats"].get("total_jumps", 0)) + jumps
	data["stats"]["total_distance_m"] = float(data["stats"].get("total_distance_m", 0.0)) + distance_m
	data["daily"]["races_today"] = int(data["daily"].get("races_today", 0)) + 1
	data["daily"]["drifts_today"] = int(data["daily"].get("drifts_today", 0)) + drifts
	add_currency(coins_earned, crystals_earned)
	var newly_unlocked: = check_achievements()
	save_game()
	return newly_unlocked
func get_track_record(track_idx: int) -> Dictionary:
	return data.get("track_records", { }).get(str(track_idx), { "best_race": 9999.0, "best_lap": 9999.0, "best_pos": 0, "stars": 0, "best_coins": 0 })
func get_total_stars() -> int:
	var total: = 0
	var recs: Dictionary = data.get("track_records", { })
	for k in recs.keys():
		total += int(recs[k].get("stars", 0))
	return total
func has_seen_story(chapter_id: String) -> bool:
	var list: Array = data.get("seen_stories", [])
	return chapter_id in list
func mark_story_seen(chapter_id: String) -> void:
	var list: Array = data.get("seen_stories", [])
	if not (chapter_id in list):
		list.append(chapter_id)
		data["seen_stories"] = list
		save_game()
func get_daily_challenges() -> Array:
	_refresh_daily_if_needed()
	var d: Dictionary = data["daily"]
	var claimed: Array = d.get("claimed", [])
	return [{ "id": "d_race", "title": "Finish 2 Races Today", "progress": min(2, int(d.get("races_today", 0))), "goal": 2, "reward_coins": 90, "reward_crystals": 1, "claimed": "d_race" in claimed, }, { "id": "d_coins", "title": "Collect 60 Gold Coins", "progress": min(60, int(d.get("coins_today", 0))), "goal": 60, "reward_coins": 120, "reward_crystals": 2, "claimed": "d_coins" in claimed, }, { "id": "d_drift", "title": "Execute 8 Drifts", "progress": min(8, int(d.get("drifts_today", 0))), "goal": 8, "reward_coins": 100, "reward_crystals": 2, "claimed": "d_drift" in claimed, },]
func claim_daily(challenge_id: String) -> bool:
	for ch in get_daily_challenges():
		if ch["id"] == challenge_id and not ch["claimed"] and int(ch["progress"]) >= int(ch["goal"]):
			var claimed: Array = data["daily"].get("claimed", [])
			claimed.append(challenge_id)
			data["daily"]["claimed"] = claimed
			add_currency(int(ch["reward_coins"]), int(ch["reward_crystals"]))
			return true
	return false
func check_achievements() -> Array:
	var unlocked: Array = data.get("achievements", [])
	var stats: Dictionary = data.get("stats", { })
	var added: Array = []
	var try_unlock: = func(aid: String, cond: bool) -> void:
		if cond and not (aid in unlocked):
			unlocked.append(aid)
			added.append(aid)
	try_unlock.call("first_race", int(stats.get("races_completed", 0)) >= 1)
	try_unlock.call("first_win", int(stats.get("races_won", 0)) >= 1)
	try_unlock.call("coin_hunter", int(stats.get("total_coins_collected", 0)) >= 250)
	try_unlock.call("crystal_seeker", int(stats.get("total_crystals_collected", 0)) >= 15)
	try_unlock.call("drift_master", int(stats.get("total_drifts", 0)) >= 20)
	try_unlock.call("half_campaign", get_unlocked_tracks() >= 5)
	try_unlock.call("champion", int(get_track_record(9).get("best_pos", 4)) == 1)
	var any_lvl5: = false
	for kid in data.get("kart_upgrades", { }).keys():
		var up: Dictionary = data["kart_upgrades"][kid]
		for sk in up.keys():
			if int(up[sk]) >= 5:
				any_lvl5 = true
	try_unlock.call("full_upgrade", any_lvl5)
	data["achievements"] = unlocked
	return added
func reset_progress() -> void:
	data = _default_data()
	save_game()
