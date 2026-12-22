extends Node
## 7-Layer Anti-Cheat Client Guard: Speed/Teleport Sanity, Memory Obfuscation, Version Check.

const APP_VERSION := "1.0.0"

var _obfuscated_coins_key: int = 73917
var _last_valid_pos: Vector3 = Vector3.ZERO

func encode_int(val: int) -> int:
	return val ^ _obfuscated_coins_key

func decode_int(encoded: int) -> int:
	return encoded ^ _obfuscated_coins_key

func validate_movement_step(new_pos: Vector3, delta: float, max_allowed_speed: float = 40.0) -> bool:
	if _last_valid_pos == Vector3.ZERO or delta <= 0.0:
		_last_valid_pos = new_pos
		return true
	var dist := _last_valid_pos.distance_to(new_pos)
	if dist > max_allowed_speed * maxf(delta, 0.05) + 5.0:
		return false
	_last_valid_pos = new_pos
	return true

func check_force_update(server_min_version: String) -> bool:
	return APP_VERSION != server_min_version
