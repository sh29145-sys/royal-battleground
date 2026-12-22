extends Node
## 2-to-6+ Finger Claw Multi-Touch HUD Layout Manager with 3 Profiles & Share Codes.

var active_profile: int = 0
var profiles: Array[Dictionary] = [
	{"name": "4-Finger Claw", "fire_scale": 1.0, "gloo_scale": 1.0, "opacity": 0.9},
	{"name": "6-Finger Pro", "fire_scale": 1.15, "gloo_scale": 1.15, "opacity": 0.8},
	{"name": "2-Finger Casual", "fire_scale": 1.1, "gloo_scale": 1.0, "opacity": 1.0}
]

func switch_profile(idx: int) -> void:
	if idx >= 0 and idx < profiles.size():
		active_profile = idx

func export_share_code() -> String:
	return "RB-HUD-%d-%s" % [active_profile + 1, Marshalls.utf8_to_base64(JSON.stringify(profiles[active_profile])).substr(0, 12)]
