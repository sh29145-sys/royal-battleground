extends Node
## Manages 20-min Match Timer, Safe Zone, Dynamic Weather Shift (Day -> Sunset -> Rain),
## Anti-Camper Heartbeat Radar, Most Wanted Bounty, 1v1 Gulag, and Victory Dance Reel.

signal weather_changed(phase_name: String)
signal camper_ping(pos: Vector3)
signal bounty_updated(target_name: String)
signal victory_celebration(winner_name: String, kills: int)

var match_time_elapsed: float = 0.0
var safe_zone_radius: float = 160.0
var weather_phase: String = "Daylight"
var _last_player_pos: Vector3 = Vector3.ZERO
var _camp_timer: float = 0.0
var _gulag_used: bool = false

func _process(delta: float) -> void:
	match_time_elapsed += delta
	_update_safe_zone(delta)
	_update_dynamic_weather()
	_check_anti_camper(delta)

func _update_safe_zone(delta: float) -> void:
	var speed_mult := float(GameState.custom_room_rules.get("zone_speed_multiplier", 1.0))
	safe_zone_radius = maxf(14.0, safe_zone_radius - (0.12 * speed_mult * delta))

func _update_dynamic_weather() -> void:
	if not FeatureFlags.is_enabled("dynamic_weather_shift"):
		return
	var next_phase := "Daylight"
	if match_time_elapsed > 720.0:
		next_phase = "Storm/Rain"
	elif match_time_elapsed > 420.0:
		next_phase = "Sunset"
	if next_phase != weather_phase:
		weather_phase = next_phase
		emit_signal("weather_changed", weather_phase)

func _check_anti_camper(delta: float) -> void:
	if not FeatureFlags.is_enabled("anti_camper_radar"):
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player:
		return
	if player.global_position.distance_to(_last_player_pos) < 1.5:
		_camp_timer += delta
		if _camp_timer >= 60.0:
			_camp_timer = 0.0
			emit_signal("camper_ping", player.global_position)
	else:
		_camp_timer = 0.0
		_last_player_pos = player.global_position

func can_enter_gulag() -> bool:
	return FeatureFlags.is_enabled("gulag_second_chance") and not _gulag_used and match_time_elapsed <= 600.0

func use_gulag() -> void:
	_gulag_used = true

func trigger_victory(winner_name: String, kills: int) -> void:
	emit_signal("victory_celebration", winner_name, kills)
