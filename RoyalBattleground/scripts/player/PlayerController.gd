extends CharacterBody3D
## PUBG-Smooth Player Controller + Free Fire Gloo Wall + Tactical Slide + Grappling Hook + Inspect-to-Fire.

signal hp_changed(new_hp: float, max_hp: float)
signal ammo_changed(in_mag: int, reserve: int)
signal kill_scored(victim_name: String, is_headshot: bool, method: String)
signal hit_received(from_dir: Vector3)

enum Stance { STAND, CROUCH, PRONE, SLIDE }

@export var walk_speed: float = 6.2
@export var sprint_speed: float = 8.8
@export var jump_velocity: float = 6.8
@export var look_sensitivity: float = 0.004

@onready var cam_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var raycast: RayCast3D = $CameraPivot/SpringArm3D/Camera3D/AimRay

var hp: float = 100.0
var max_hp: float = 100.0
var boost: float = 0.0
var stance: Stance = Stance.STAND
var is_scoped: bool = false
var is_inspecting: bool = false
var peek_dir: int = 0 # -1 Left, 0 Center, 1 Right
var gloo_walls: int = 5
var ammo_in_mag: int = 30
var reserve_ammo: int = 120
var kills: int = 0

var touch_move_vec: Vector2 = Vector2.ZERO
var _slide_timer: float = 0.0
var _fire_cooldown: float = 0.0
var _target_cam_height: float = 1.55

func _ready() -> void:
	add_to_group("combatants")
	add_to_group("player")
	emit_signal("hp_changed", hp, max_hp)
	emit_signal("ammo_changed", ammo_in_mag, reserve_ammo)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			rotate_look(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotate_look(event.relative)

func rotate_look(rel: Vector2) -> void:
	var sens := look_sensitivity * (0.55 if is_scoped else 1.0)
	rotate_y(-rel.x * sens)
	cam_pivot.rotation.x = clampf(cam_pivot.rotation.x - rel.y * sens, -1.15, 1.15)

func _physics_process(delta: float) -> void:
	_fire_cooldown = maxf(0.0, _fire_cooldown - delta)

	if not is_on_floor():
		velocity.y -= 20.0 * delta

	# Smooth stance height & peek camera offset (no snapping!)
	match stance:
		Stance.STAND: _target_cam_height = 1.55
		Stance.CROUCH: _target_cam_height = 1.05
		Stance.PRONE: _target_cam_height = 0.45
		Stance.SLIDE:
			_target_cam_height = 0.75
			_slide_timer -= delta
			if _slide_timer <= 0.0:
				stance = Stance.CROUCH

	cam_pivot.position.y = lerpf(cam_pivot.position.y, _target_cam_height, 12.0 * delta)
	cam_pivot.position.x = lerpf(cam_pivot.position.x, float(peek_dir) * 0.55, 12.0 * delta)
	camera.fov = lerpf(camera.fov, 38.0 if is_scoped else 72.0, 14.0 * delta)

	# Boost passive heal
	if boost > 0.0 and hp < max_hp:
		hp = minf(max_hp, hp + 2.5 * delta)
		boost = maxf(0.0, boost - 2.0 * delta)
		emit_signal("hp_changed", hp, max_hp)

	# 8-Way Movement (Touch Joystick + Keyboard)
	var kb_dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	var input_dir := touch_move_vec if touch_move_vec.length() > 0.05 else kb_dir
	var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var spd := walk_speed
	if stance == Stance.SLIDE:
		spd = sprint_speed * 1.35
	elif stance == Stance.CROUCH:
		spd = walk_speed * 0.65
	elif stance == Stance.PRONE:
		spd = walk_speed * 0.4
	elif input_dir.length() > 0.85:
		spd = sprint_speed

	if move_dir.length() > 0.01:
		velocity.x = move_toward(velocity.x, move_dir.x * spd, 32.0 * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * spd, 32.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 28.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 28.0 * delta)

	move_and_slide()

func action_jump() -> void:
	if is_on_floor():
		stance = Stance.STAND
		velocity.y = jump_velocity

func action_crouch() -> void:
	if velocity.length() > 6.8 and FeatureFlags.is_enabled("tactical_slide") and stance == Stance.STAND:
		stance = Stance.SLIDE
		_slide_timer = 0.55
	else:
		stance = Stance.STAND if stance == Stance.CROUCH else Stance.CROUCH

func action_prone() -> void:
	stance = Stance.STAND if stance == Stance.PRONE else Stance.PRONE

func action_peek(dir: int) -> void:
	peek_dir = 0 if peek_dir == dir else dir

func action_scope() -> void:
	is_scoped = not is_scoped

func action_inspect() -> void:
	if FeatureFlags.is_enabled("weapon_inspect"):
		is_inspecting = not is_inspecting

func action_fire() -> void:
	# Instant Inspect-to-Fire Cancel!
	var was_inspecting := is_inspecting
	is_inspecting = false
	if _fire_cooldown > 0.0 or ammo_in_mag <= 0:
		return
	_fire_cooldown = 0.11
	ammo_in_mag -= 1
	emit_signal("ammo_changed", ammo_in_mag, reserve_ammo)

	# Recoil reduction when Crouch/Prone
	var recoil_mult := 0.55 if stance == Stance.PRONE else (0.75 if stance == Stance.CROUCH else 1.0)
	cam_pivot.rotation.x = clampf(cam_pivot.rotation.x + 0.015 * recoil_mult, -1.15, 1.15)

	if raycast and raycast.is_colliding():
		var hit_obj := raycast.get_collider()
		if hit_obj and hit_obj.is_in_group("explosive_barrels"):
			hit_obj.queue_free()
		elif hit_obj and hit_obj.has_method("take_damage"):
			var dmg := 26.0
			var is_hs := randf() < 0.25
			if is_hs:
				dmg *= 2.0
			var was_alive := true
			if "hp" in hit_obj:
				was_alive = hit_obj.hp > 0.0
			hit_obj.take_damage(dmg, GameState.player_name, is_hs)
			if was_alive and "hp" in hit_obj and hit_obj.hp <= 0.0:
				kills += 1
				var method := "Inspect-to-Kill" if was_inspecting else ("Headshot" if is_hs else "Elimination")
				emit_signal("kill_scored", hit_obj.bot_name if "bot_name" in hit_obj else "Enemy", is_hs, method)

func action_reload() -> void:
	var needed := 30 - ammo_in_mag
	var take := mini(needed, reserve_ammo)
	ammo_in_mag += take
	reserve_ammo -= take
	emit_signal("ammo_changed", ammo_in_mag, reserve_ammo)

func action_gloo_wall() -> void:
	if gloo_walls <= 0:
		return
	gloo_walls -= 1
	var wall := StaticBody3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3.4, 2.3, 0.35)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.72, 1.0, 1)
	mesh.set_surface_override_material(0, mat)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	col.shape = shape
	wall.add_child(mesh)
	wall.add_child(col)
	get_parent().add_child(wall)
	wall.global_position = global_position + (-transform.basis.z * 2.8) + Vector3(0, 1.15, 0)
	wall.look_at(global_position + Vector3(0, 1.15, 0), Vector3.UP)

func action_grappling_hook() -> void:
	if not FeatureFlags.is_enabled("grappling_hook"):
		return
	if raycast and raycast.is_colliding():
		var pt := raycast.get_collision_point()
		if global_position.distance_to(pt) <= 35.0:
			global_position = pt + Vector3(0, 1.2, 0)

func action_unstuck() -> void:
	global_position += Vector3(0, 2.5, 0)

func take_damage(amount: float, attacker_name: String, is_headshot: bool = false) -> void:
	hp = maxf(0.0, hp - amount)
	emit_signal("hp_changed", hp, max_hp)
	emit_signal("hit_received", Vector3.BACK)
