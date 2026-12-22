extends CharacterBody3D
## Human-like Smart Bot AI: Cover-seeking, Gloo Wall when hit, Tactical Push/Retreat, Third-party response.

signal bot_eliminated(bot_node: Node3D, killer_name: String)

enum Tier { CASUAL, TACTICAL, PRO }
enum State { PATROL, COMBAT, TAKE_COVER, HEAL, ROTATE_ZONE }

const BOT_NAMES: Array[String] = [
	"Aarav_OP", "VikramX", "Rohan_YT", "Zaid_77", "Kabir_Pro",
	"Arjun_FF", "Samar_BG", "Nikhil_99", "Dev_Sniper", "Karan_Clutch"
]

@export var skill_tier: Tier = Tier.TACTICAL
var bot_name: String = "Aarav_OP"
var hp: float = 100.0
var gloo_walls: int = 3
var state: State = State.PATROL
var target: Node3D = null

var _state_timer: float = 0.0
var _fire_cooldown: float = 0.0
var _strafe_dir: float = 1.0
var _patrol_dir: Vector3 = Vector3.FORWARD

func _ready() -> void:
	add_to_group("combatants")
	add_to_group("bots")
	bot_name = "%s_%d" % [BOT_NAMES[randi() % BOT_NAMES.size()], randi() % 90 + 10]
	_pick_new_patrol()

func _physics_process(delta: float) -> void:
	if hp <= 0.0:
		return

	if not is_on_floor():
		velocity.y -= 20.0 * delta

	_state_timer -= delta
	_fire_cooldown -= delta

	if not is_instance_valid(target):
		target = _find_nearest_enemy()

	match state:
		State.PATROL:
			_move_dir(_patrol_dir, 4.5, delta)
			if _state_timer <= 0.0:
				_pick_new_patrol()
			if target and global_position.distance_to(target.global_position) < 48.0:
				state = State.COMBAT

		State.COMBAT:
			if not target:
				state = State.PATROL
			else:
				var to_target := target.global_position - global_position
				var dist := to_target.length()
				look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)

				# Jiggle / Strafe like a real human player
				var strafe := transform.basis.x * _strafe_dir
				if _state_timer <= 0.0:
					_strafe_dir *= -1.0
					_state_timer = randf_range(0.7, 1.5)

				var move_vec := strafe
				if dist > 22.0:
					move_vec += -transform.basis.z * 0.7
				elif dist < 10.0:
					move_vec += transform.basis.z * 0.5
				_move_dir(move_vec.normalized(), 5.5, delta)

				if _fire_cooldown <= 0.0 and dist < 55.0:
					_shoot_at_target(dist)
					_fire_cooldown = 0.25 if skill_tier == Tier.PRO else 0.45

		State.TAKE_COVER:
			_move_dir((transform.basis.x * _strafe_dir - transform.basis.z * 0.4).normalized(), 6.8, delta)
			if _state_timer <= 0.0:
				state = State.HEAL if hp < 55.0 else State.COMBAT
				_state_timer = 1.5

		State.HEAL:
			velocity.x = 0.0
			velocity.z = 0.0
			hp = minf(100.0, hp + 20.0 * delta)
			if hp >= 85.0 or _state_timer <= 0.0:
				state = State.COMBAT

	move_and_slide()

func _move_dir(dir: Vector3, speed: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, dir.x * speed, 24.0 * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, 24.0 * delta)

func _pick_new_patrol() -> void:
	var angle := randf() * TAU
	_patrol_dir = Vector3(cos(angle), 0.0, sin(angle))
	_state_timer = randf_range(2.0, 5.0)

func _find_nearest_enemy() -> Node3D:
	var best: Node3D = null
	var best_dist := 60.0
	for node in get_tree().get_nodes_in_group("combatants"):
		if node == self or not is_instance_valid(node):
			continue
		var d := global_position.distance_to(node.global_position)
		if d < best_dist:
			best_dist = d
			best = node
	return best

func _shoot_at_target(dist: float) -> void:
	if not target or not target.has_method("take_damage"):
		return
	var accuracy := 0.35 if skill_tier == Tier.CASUAL else (0.55 if skill_tier == Tier.TACTICAL else 0.72)
	if dist > 35.0:
		accuracy *= 0.65
	if randf() <= accuracy:
		target.take_damage(randf_range(8.0, 14.0), bot_name, false)

func take_damage(amount: float, attacker_name: String, is_headshot: bool = false) -> void:
	hp -= amount
	# Human-like reaction: deploy Gloo Wall when hit and take cover!
	if hp > 0.0 and gloo_walls > 0 and skill_tier != Tier.CASUAL and state != State.TAKE_COVER:
		gloo_walls -= 1
		state = State.TAKE_COVER
		_state_timer = 1.2
		_spawn_bot_gloo_wall()
	if hp <= 0.0:
		emit_signal("bot_eliminated", self, attacker_name)
		queue_free()

func _spawn_bot_gloo_wall() -> void:
	var wall := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3.2, 2.2, 0.35)
	mesh_inst.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.68, 0.95, 1)
	mesh_inst.set_surface_override_material(0, mat)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	col.shape = shape
	wall.add_child(mesh_inst)
	wall.add_child(col)
	get_parent().add_child(wall)
	wall.global_position = global_position + (-transform.basis.z * 2.4) + Vector3(0, 1.1, 0)
	wall.look_at(global_position + Vector3(0, 1.1, 0), Vector3.UP)
