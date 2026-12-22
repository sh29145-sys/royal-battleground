extends Node
## Lightweight 0-Lag Kill-Cam & 9:16 Auto-Reel Metadata Recorder (Headshots, Inspect-Kills, Finishers, Winning Dance).

signal reel_generated(reel_info: Dictionary)

var _saved_reels: Array[Dictionary] = []

func record_highlight(event_type: String, victim_name: String, weapon_name: String) -> Dictionary:
	if not FeatureFlags.is_enabled("reels_status_creator"):
		return {}
	var reel := {
		"type": event_type, # Headshot / Inspect-to-Kill / Finisher / Winning Dance
		"player": GameState.player_name,
		"victim": victim_name,
		"weapon": weapon_name,
		"aspect": "9:16",
		"watermark": "Royal Battleground • " + GameState.DEVELOPER_CREDIT,
		"share_caption": "🔥 मैंने Royal Battleground में %s किया! अभी 1-Click Free APK डाउनलोड करें 👉 %s" % [event_type, GameState.APK_SHARE_URL]
	}
	_saved_reels.append(reel)
	emit_signal("reel_generated", reel)
	return reel

func get_saved_reels() -> Array[Dictionary]:
	return _saved_reels
