extends Node
## Global player state, match config, custom room rules, and settings.

const GAME_TITLE := "Royal Battleground"
const DEVELOPER_CREDIT := "Developer by Saddam"
const FOUNDER_BILLBOARD_TEXT := "Welcome to Royal Battleground — By Saddam"
const APK_SHARE_URL := "https://sh29145-sys.github.io/royal-battleground/download-page/"

var player_id: String = "RB-104829"
var player_name: String = "Saddam_Pro"
var battle_coins: int = 1200
var merit_score: int = 100
var rank_tier: String = "Gold II"
var referral_count: int = 0
var unlocked_skins: Array[String] = ["Default_M416", "Sher_4x4_Default", "Cobra_200_Default"]

# Match Configuration
var selected_mode: String = "Battle Royale (20 Min)"
var is_offline_match: bool = true
var match_duration_sec: float = 1200.0 # 20 minutes
var max_real_players: int = 20
var total_match_slots: int = 100

# Custom Room Pro Ruleset
var custom_room_rules: Dictionary = {
	"unlimited_gloo_wall": false,
	"only_headshot": false,
	"only_sniper": false,
	"zone_speed_multiplier": 1.0,
	"fall_damage": true
}

# Settings (Controls, Graphics, Audio)
var settings: Dictionary = {
	"language": "Hinglish",
	"graphics_quality": "Balanced", # Smooth / Balanced / HD
	"fps_limit": 60,
	"view_distance": "High",
	"aim_assist": "Normal", # Off / Normal / Strong
	"scope_mode": "Tap", # Tap / Hold / Mixed
	"peek_mode": "Tap",
	"gyroscope": "Scope On", # Off / Scope On / Always On
	"master_volume": 0.9,
	"sfx_volume": 1.0,
	"music_volume": 0.5,
	"voice_volume": 0.9,
	"claw_preset": "4-Finger",
	"hit_effect_color": "Red"
}

var friends_list: Array[Dictionary] = [
	{"id": "RB-220194", "name": "Aarav_OP", "status": "Online"},
	{"id": "RB-338812", "name": "VikramX", "status": "In-Match"},
	{"id": "RB-449011", "name": "Zaid_77", "status": "Offline"}
]

func add_coins(amount: int) -> void:
	battle_coins = max(0, battle_coins + amount)
