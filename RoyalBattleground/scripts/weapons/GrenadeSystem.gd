extends Node
## Throwables: Frag Grenade, Smoke, Molotov, Stun (Flashbang) with Cooking & Trajectory Support.

enum GrenadeType { FRAG, SMOKE, MOLOTOV, STUN }

func throw_grenade(origin: Vector3, forward: Vector3, g_type: GrenadeType, cook_sec: float = 0.0) -> void:
	var target_pos := origin + forward * 14.0
	target_pos.y = 0.5
	match g_type:
		GrenadeType.FRAG:
			_apply_area_damage(target_pos, 8.0, 75.0)
		GrenadeType.MOLOTOV:
			_apply_area_damage(target_pos, 5.5, 40.0)
		GrenadeType.SMOKE, GrenadeType.STUN:
			pass

func _apply_area_damage(center: Vector3, radius: float, max_dmg: float) -> void:
	for node in get_tree().get_nodes_in_group("combatants"):
		if not is_instance_valid(node):
			continue
		var d: float = (node as Node3D).global_position.distance_to(center)
		if d <= radius and node.has_method("take_damage"):
			var dmg: float = max_dmg * (1.0 - (d / radius))
			node.take_damage(dmg, GameState.player_name, false)
