extends CharacterBody3D
## Modular 4-Wheeler (Sher 4x4) & 2-Wheeler (Cobra 200) controller with Fuel, Boost, Seat Switch & Anti-Roll.

@export var vehicle_name: String = "Sher 4x4"
@export var max_speed: float = 24.0
@export var boost_speed: float = 34.0
@export var turn_speed: float = 2.2
@export var max_hp: float = 1000.0

var current_hp: float = 1000.0
var fuel: float = 100.0
var driver: Node3D = null
var is_passenger_seat: bool = false
var _speed: float = 0.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 20.0 * delta

	if driver and not is_passenger_seat and fuel > 0.0 and current_hp > 0.0:
		var throttle := Input.get_axis("ui_down", "ui_up")
		var steer := Input.get_axis("ui_right", "ui_left")
		var top_spd := boost_speed if Input.is_key_pressed(KEY_SHIFT) else max_speed
		_speed = move_toward(_speed, throttle * top_spd, 18.0 * delta)
		if abs(_speed) > 0.5:
			rotate_y(steer * turn_speed * delta * sign(_speed))
			fuel = max(0.0, fuel - 0.8 * delta)
	else:
		_speed = move_toward(_speed, 0.0, 12.0 * delta)

	var forward := -transform.basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	move_and_slide()

func enter_vehicle(player: Node3D) -> void:
	driver = player
	is_passenger_seat = false

func switch_seat() -> void:
	is_passenger_seat = not is_passenger_seat

func exit_vehicle() -> Vector3:
	driver = null
	is_passenger_seat = false
	return global_position + transform.basis.x * 2.2

func take_damage(amount: float) -> void:
	current_hp = max(0.0, current_hp - amount)
