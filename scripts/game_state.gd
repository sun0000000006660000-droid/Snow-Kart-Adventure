extends Node
enum GameMode { CHAMPIONSHIP, TIME_TRIAL, COIN_RUSH, SNOWSTORM_SURVIVAL, }
enum Difficulty { EASY, MEDIUM, HARD, }
const CHARACTERS: = { "lachu": { "id": "lachu", "name": "LACHU", "title": "The Brave Girl", "tagline": "A small girl... with a big purpose.", "age": "7–9", "height": "127 cm", "role": "Hope & Courage", "default_kart": "sun_striker", "primary_color": Color(0.99, 0.78, 0.08), "accent_color": Color(0.12, 0.12, 0.14), "emblem": "sun", "portrait": "res://assets/portraits/lachu_portrait.png", "full_art": "res://assets/portraits/lachu_card.png", "stats": { "speed": 84, "accel": 88, "handling": 86, "boost": 90 }, }, "ava": { "id": "ava", "name": "AVA", "title": "The Cosmic Mind", "tagline": "Knowledge is the key to a better tomorrow.", "age": "10–11", "height": "127 cm", "role": "Cosmic Mind", "default_kart": "moon_glide", "primary_color": Color(0.1, 0.44, 0.96), "accent_color": Color(0.08, 0.11, 0.22), "emblem": "moon", "portrait": "res://assets/portraits/ava_portrait.png", "full_art": "res://assets/portraits/ava_card.png", "stats": { "speed": 89, "accel": 82, "handling": 92, "boost": 85 }, }, "shadow": { "id": "shadow", "name": "SHADOW", "title": "The Loyal Guardian", "tagline": "Always by their side... no matter what.", "age": "4 (Dog Yrs)", "height": "68 cm", "role": "Protector / Companion", "default_kart": "frost_hound", "primary_color": Color(0.76, 0.84, 0.92), "accent_color": Color(0.1, 0.12, 0.16), "emblem": "sun", "portrait": "res://assets/portraits/shadow_portrait.png", "full_art": "res://assets/portraits/shadow_card.png", "unlock_crystals": 15, "stats": { "speed": 90, "accel": 91, "handling": 88, "boost": 92 }, }, }
const KARTS: = { "sun_striker": { "id": "sun_striker", "name": "Sun Striker", "owner": "lachu", "cost_coins": 0, "cost_crystals": 0, "base_color": Color(0.99, 0.78, 0.06), "trim_color": Color(0.08, 0.1, 0.14), "glow_color": Color(0.1, 0.72, 1.0), "emblem": "sun", "base_speed": 37.0, "base_accel": 23.0, "base_handling": 2.45, "base_braking": 28.0, "base_boost": 100.0, "description": "Lachu's agile yellow snow kart emblazoned with the golden Sun crest.", }, "moon_glide": { "id": "moon_glide", "name": "Moon Glide", "owner": "ava", "cost_coins": 0, "cost_crystals": 0, "base_color": Color(0.08, 0.42, 0.95), "trim_color": Color(0.06, 0.09, 0.18), "glow_color": Color(0.24, 0.84, 1.0), "emblem": "moon", "base_speed": 38.0, "base_accel": 21.8, "base_handling": 2.65, "base_braking": 29.0, "base_boost": 95.0, "description": "Ava's precision cosmic-blue snow cruiser tuned for razor-sharp drifts.", }, "frost_viper": { "id": "frost_viper", "name": "Frost Viper", "owner": "any", "cost_coins": 250, "cost_crystals": 0, "base_color": Color(0.88, 0.16, 0.22), "trim_color": Color(0.1, 0.1, 0.14), "glow_color": Color(1.0, 0.46, 0.14), "emblem": "sun", "base_speed": 39.2, "base_accel": 22.8, "base_handling": 2.48, "base_braking": 27.5, "base_boost": 105.0, "description": "High-output alpine racer built for long straights and bold overtakes.", }, "aurora_spark": { "id": "aurora_spark", "name": "Aurora Spark", "owner": "any", "cost_coins": 0, "cost_crystals": 12, "base_color": Color(0.06, 0.78, 0.74), "trim_color": Color(0.12, 0.1, 0.26), "glow_color": Color(0.32, 1.0, 0.68), "emblem": "moon", "base_speed": 39.8, "base_accel": 24.0, "base_handling": 2.72, "base_braking": 30.0, "base_boost": 112.0, "description": "Infused with northern lights energy for effortless drift chaining.", }, "frost_hound": { "id": "frost_hound", "name": "Shadow Hound", "owner": "shadow", "cost_coins": 0, "cost_crystals": 15, "base_color": Color(0.14, 0.17, 0.22), "trim_color": Color(0.86, 0.9, 0.96), "glow_color": Color(1.0, 0.78, 0.18), "emblem": "sun", "base_speed": 40.5, "base_accel": 25.0, "base_handling": 2.75, "base_braking": 32.0, "base_boost": 118.0, "description": "Guardian-grade prototype inspired by Shadow's tactical Last Sun harness.", }, "solar_apex": { "id": "solar_apex", "name": "Solar Apex", "owner": "any", "cost_coins": 600, "cost_crystals": 25, "base_color": Color(1.0, 0.56, 0.08), "trim_color": Color(0.14, 0.1, 0.08), "glow_color": Color(1.0, 0.9, 0.3), "emblem": "sun", "base_speed": 41.5, "base_accel": 25.8, "base_handling": 2.8, "base_braking": 32.5, "base_boost": 125.0, "description": "Championship machine powered by a miniature SUN CORE capacitor.", }, }
const PAINTS: = [{ "id": "default", "name": "Signature", "color": Color(1, 1, 1), "use_default": true, "cost_coins": 0, "cost_crystals": 0 }, { "id": "sunburst", "name": "Sunburst Gold", "color": Color(1.0, 0.76, 0.05), "use_default": false, "cost_coins": 0, "cost_crystals": 0 }, { "id": "cosmic_blue", "name": "Cosmic Blue", "color": Color(0.08, 0.42, 0.98), "use_default": false, "cost_coins": 0, "cost_crystals": 0 }, { "id": "crimson", "name": "Crimson Rush", "color": Color(0.9, 0.14, 0.22), "use_default": false, "cost_coins": 80, "cost_crystals": 0 }, { "id": "aurora_teal", "name": "Aurora Teal", "color": Color(0.06, 0.8, 0.72), "use_default": false, "cost_coins": 120, "cost_crystals": 0 }, { "id": "starlight", "name": "Starlight Violet", "color": Color(0.56, 0.24, 0.96), "use_default": false, "cost_coins": 0, "cost_crystals": 6 }, { "id": "glacier_white", "name": "Glacier Chrome", "color": Color(0.86, 0.94, 1.0), "use_default": false, "cost_coins": 150, "cost_crystals": 0 },]
const WHEEL_STYLES: = [{ "id": "alpine", "name": "Alpine Tread", "rim_color": Color(0.16, 0.62, 1.0), "scale": 1.0, "cost_coins": 0, "cost_crystals": 0 }, { "id": "monster_snow", "name": "Deep Snow", "rim_color": Color(0.98, 0.78, 0.12), "scale": 1.12, "cost_coins": 100, "cost_crystals": 0 }, { "id": "ice_spike", "name": "Glacier Grip", "rim_color": Color(0.32, 0.95, 0.98), "scale": 1.04, "cost_coins": 140, "cost_crystals": 0 }, { "id": "solar_gold", "name": "Solar Forged", "rim_color": Color(1.0, 0.62, 0.08), "scale": 1.08, "cost_coins": 0, "cost_crystals": 8 },]
const FX_STYLES: = [{ "id": "snow_spray", "name": "Powder Snow", "color": Color(0.92, 0.96, 1.0), "cost_coins": 0, "cost_crystals": 0 }, { "id": "sun_sparks", "name": "Sun Sparks", "color": Color(1.0, 0.8, 0.16), "cost_coins": 90, "cost_crystals": 0 }, { "id": "frost_nova", "name": "Frost Nova", "color": Color(0.24, 0.88, 1.0), "cost_coins": 120, "cost_crystals": 0 }, { "id": "aurora_trail", "name": "Aurora Flame", "color": Color(0.45, 1.0, 0.65), "cost_coins": 0, "cost_crystals": 10 },]
const STORY_CHAPTERS: = [{ "id": "prologue", "before_track": 0, "title": "THE ANCIENT SIGNAL", "speaker": "LACHU & AVA", "portrait": "res://assets/portraits/promo_key_art.jpg", "body": "High above the alpine ridge, an abandoned winter racing facility awakens after centuries of silence. A pillar of blue energy erupts from the mountain citadel — calling out to Lachu's Sun emblem and Ava's Moon pendant.", }, { "id": "ch2", "before_track": 3, "title": "ECHOES ON THE ICE", "speaker": "AVA — THE COSMIC MIND", "portrait": "res://assets/portraits/ava_card.png", "body": "Every checkpoint we cross charges the signal. Beneath the frozen lake lies an older conduit leading toward the mountain heart. Shadow picked up a metallic hum beneath the ice — we're getting closer to the SUN CORE.", }, { "id": "ch3", "before_track": 6, "title": "INTO THE WHITEOUT", "speaker": "SHADOW — THE GUARDIAN", "portrait": "res://assets/portraits/shadow_card.png", "body": "A fierce snowstorm shields the upper canyon highway. The ancient facility tests both courage and precision. Keep your lights bright, follow the flares, and drift together through the blizzard.", }, { "id": "finale", "before_track": 9, "title": "THE LAST SUN", "speaker": "LACHU — THE BRAVE GIRL", "portrait": "res://assets/portraits/lachu_card.png", "body": "The northern lights bend around the citadel dome. We've gathered every Sun Fragment across the mountains. One final championship race will awaken the SUN CORE and bring warmth back to THE LAST SUN!", }, { "id": "epilogue", "before_track": -1, "title": "SUN CORE AWAKENED!", "speaker": "LACHU, AVA & SHADOW", "portrait": "res://assets/portraits/promo_key_art.jpg", "body": "A radiant golden dawn washes across every alpine peak! Lachu and Ava stand beneath the restored SUN CORE beam as the Snow Rush Championship crowns its heroes. Hope lives on — and new challengers await!", },]
const ACHIEVEMENTS: = [{ "id": "first_race", "title": "First Snow", "desc": "Complete your first race." }, { "id": "first_win", "title": "Alpine Victor", "desc": "Finish in 1st place." }, { "id": "coin_hunter", "title": "Coin Collector", "desc": "Collect 250 total gold coins." }, { "id": "crystal_seeker", "title": "Crystal Seeker", "desc": "Collect 15 purple crystals." }, { "id": "drift_master", "title": "Drift Artist", "desc": "Perform 20 drifts." }, { "id": "full_upgrade", "title": "Peak Tuning", "desc": "Upgrade any kart stat to level 5." }, { "id": "half_campaign", "title": "Mountain Climber", "desc": "Unlock 5 championship tracks." }, { "id": "champion", "title": "The Last Sun Champion", "desc": "Win Track 10: The Last Sun." },]
var selected_character: String = "lachu"
var selected_kart: String = "sun_striker"
var selected_track_index: int = 0
var selected_mode: GameMode = GameMode.CHAMPIONSHIP
var selected_difficulty: Difficulty = Difficulty.MEDIUM
var pending_story_chapter: String = ""
var last_race_results: Dictionary = { }
var return_scene_after_story: String = "res://scenes/Race.tscn"
var graphics_quality: int = 1
var camera_mode: int = 0
var auto_accel: bool = true
var control_mode: int = 0
var tilt_sensitivity: float = 1.25
var tilt_dead_zone: float = 0.08
var tilt_invert: bool = false
var tilt_calibration_offset: float = 0.0
var speed_cap_kmh: int = 150
func get_speed_cap_ms() -> float:
	return float(clampi(speed_cap_kmh, 100, 180)) / 3.6
func get_effective_kart_stats(kart_id: String = "") -> Dictionary:
	var kid: = kart_id if kart_id != "" else selected_kart
	var base: Dictionary = KARTS.get(kid, KARTS["sun_striker"])
	var up: Dictionary = SaveManager.get_kart_upgrades(kid)
	var eng: int = int(up.get("engine", 1))
	var acc: int = int(up.get("accel", 1))
	var hnd: int = int(up.get("handling", 1))
	var brk: int = int(up.get("braking", 1))
	var bst: int = int(up.get("boost", 1))
	return { "max_speed": float(base["base_speed"]) + (eng - 1) * 2.2, "accel": float(base["base_accel"]) + (acc - 1) * 2.0, "handling": float(base["base_handling"]) + (hnd - 1) * 0.16, "braking": float(base["base_braking"]) + (brk - 1) * 2.5, "boost_capacity": float(base["base_boost"]) + (bst - 1) * 14.0, "engine_lvl": eng, "accel_lvl": acc, "handling_lvl": hnd, "braking_lvl": brk, "boost_lvl": bst, }
func get_kart_paint_color(kart_id: String) -> Color:
	var custom: Dictionary = SaveManager.get_kart_customization(kart_id)
	var paint_id: String = str(custom.get("paint", "default"))
	for p in PAINTS:
		if p["id"] == paint_id:
			if p["use_default"]:
				return KARTS.get(kart_id, KARTS["sun_striker"])["base_color"]
			return p["color"]
	return KARTS.get(kart_id, KARTS["sun_striker"])["base_color"]
func get_wheel_style(kart_id: String) -> Dictionary:
	var custom: Dictionary = SaveManager.get_kart_customization(kart_id)
	var wid: String = str(custom.get("wheels", "alpine"))
	for w in WHEEL_STYLES:
		if w["id"] == wid:
			return w
	return WHEEL_STYLES[0]
func get_fx_style(kart_id: String) -> Dictionary:
	var custom: Dictionary = SaveManager.get_kart_customization(kart_id)
	var fid: String = str(custom.get("fx", "snow_spray"))
	for f in FX_STYLES:
		if f["id"] == fid:
			return f
	return FX_STYLES[0]
func get_story_chapter(chapter_id: String) -> Dictionary:
	for c in STORY_CHAPTERS:
		if c["id"] == chapter_id:
			return c
	return { }
func get_story_before_track(track_idx: int) -> Dictionary:
	for c in STORY_CHAPTERS:
		if int(c["before_track"]) == track_idx:
			return c
	return { }
func start_race(track_idx: int, mode: GameMode = selected_mode, check_story: bool = true) -> void:
	selected_track_index = clampi(track_idx, 0, 9)
	selected_mode = mode
	if check_story and mode == GameMode.CHAMPIONSHIP:
		var ch: = get_story_before_track(selected_track_index)
		if not ch.is_empty() and not SaveManager.has_seen_story(str(ch["id"])):
			pending_story_chapter = str(ch["id"])
			return_scene_after_story = "res://scenes/Race.tscn"
			get_tree().change_scene_to_file("res://scenes/StoryIntro.tscn")
			return
	get_tree().change_scene_to_file("res://scenes/Race.tscn")
func format_time(seconds: float) -> String:
	if seconds <= 0.0 or seconds >= 9999.0:
		return "--:--.--"
	var mins: = int(seconds) / 60
	var secs: = int(seconds) % 60
	var hundredths: = int((seconds - floor(seconds)) * 100.0)
	return "%02d:%02d.%02d" % [mins, secs, hundredths]
func get_mode_name(mode: GameMode) -> String:
	match mode:
		GameMode.CHAMPIONSHIP:
			return "CHAMPIONSHIP"
		GameMode.TIME_TRIAL:
			return "TIME TRIAL"
		GameMode.COIN_RUSH:
			return "COIN RUSH"
		GameMode.SNOWSTORM_SURVIVAL:
			return "STORM SURVIVAL"
	return "RACE"
func get_difficulty_name(diff: Difficulty) -> String:
	match diff:
		Difficulty.EASY:
			return "EASY"
		Difficulty.MEDIUM:
			return "MEDIUM"
		Difficulty.HARD:
			return "HARD"
	return "MEDIUM"
