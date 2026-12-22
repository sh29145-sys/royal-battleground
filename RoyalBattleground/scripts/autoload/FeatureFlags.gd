extends Node
## Central Feature Flags controlled locally and synced from Admin Panel.
## Every heavy feature can be toggled ON/OFF without updating the APK.

signal flags_updated

const SUPABASE_URL := "https://eavxpbshjdnjalufsdjc.supabase.co"
const SUPABASE_KEY := "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVhdnhwYnNoamRuamFsdWZzZGpjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc5Mjg2MTksImV4cCI6MjExMzUwNDYxOX0.NBkOXWYG5fGfOPAXZZsite-DKoXY6fldwh88QRG6gcQ"

func _ready() -> void:
	sync_from_supabase()

func sync_from_supabase() -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(func(_res: int, code: int, _hdrs: PackedStringArray, body: PackedByteArray) -> void:
		if code == 200:
			var parsed = JSON.parse_string(body.get_string_from_utf8())
			if typeof(parsed) == TYPE_ARRAY and parsed.size() > 0 and parsed[0].has("flags"):
				apply_remote_config(parsed[0]["flags"])
		http.queue_free()
	)
	var headers := PackedStringArray(["apikey: " + SUPABASE_KEY, "Authorization: Bearer " + SUPABASE_KEY])
	http.request(SUPABASE_URL + "/rest/v1/game_config?id=eq.1&select=flags,ads", headers)

var flags: Dictionary = {
	# Core 6 Unique Features
	"offline_mode": true,
	"zero_pay_to_win": true,
	"destructible_doors_barrels": true,
	"dynamic_weather_shift": true,
	"auto_kill_clip": true,
	"desi_quick_chat": true,

	# 10 Heavy Crowd-Pulling Features
	"kill_cam_replay": true,
	"reels_status_creator": true,
	"free_custom_rooms": true,
	"grappling_hook": true,
	"proximity_all_mic": true,
	"anti_camper_radar": true,
	"most_wanted_bounty": true,
	"revival_drone": true,
	"thermal_scope_bayonet": true,
	"gulag_second_chance": true,

	# Pro & Social Features
	"tactical_slide": true,
	"smart_3d_ping": true,
	"buy_station": true,
	"finisher_move": true,
	"weapon_inspect": true,
	"winning_dance_reel": true,
	"sunday_royal_cup": false,
	"hype_announcer": true,
	"invite_free_skin": true,

	# Dynamic Ads & Founder Branding
	"founder_billboard_enabled": true,
	"founder_photo_url": "",
	"dynamic_hoarding_ads": true,
	"dynamic_vehicle_ads": true,
	"maintenance_mode": false
}

func is_enabled(flag_name: String) -> bool:
	return bool(flags.get(flag_name, false))

func set_flag(flag_name: String, value: bool) -> void:
	flags[flag_name] = value
	emit_signal("flags_updated")

func apply_remote_config(remote_dict: Dictionary) -> void:
	for k in remote_dict.keys():
		flags[k] = remote_dict[k]
	emit_signal("flags_updated")
