extends Node3D
## Builds the crystal-clear, vibrant 3D Hybrid Battleground: Roads, Buildings, Explosive Barrels,
## MultiMesh Trees/Grass (0-Lag), Founder's Billboard, Vehicles, and Smart Bots.

const DynamicAdManagerScript = preload("res://scripts/ads/DynamicAdManager.gd")
const SmartBotScript = preload("res://scripts/ai/SmartBotAI.gd")
const VehicleScript = preload("res://scripts/vehicles/VehicleController.gd")
const MatchManagerScript = preload("res://scripts/features/MatchManager.gd")
const KillCamReelsScript = preload("res://scripts/features/KillCamAndReels.gd")
const AntiCheatScript = preload("res://scripts/network/AntiCheatClient.gd")

@onready var ad_manager: Node = DynamicAdManagerScript.new()
@onready var match_manager: Node = MatchManagerScript.new()
@onready var reels_manager: Node = KillCamReelsScript.new()
@onready var anti_cheat: Node = AntiCheatScript.new()

func _ready() -> void:
	add_child(ad_manager)
	add_child(match_manager)
	add_child(reels_manager)
	add_child(anti_cheat)
	_setup_environment()
	_build_ground_and_roads()
	_build_buildings_and_barrels()
	_build_multimesh_trees()
	_build_billboards()
	_spawn_vehicles()
	_spawn_bots(14)

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_light_color = Color(0.65, 0.82, 0.96, 1)
	env.fog_density = 0.0018

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

func _build_ground_and_roads() -> void:
	# Vibrant, crisp grass terrain
	var ground := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(360, 360)
	mesh_inst.mesh = plane
	var grass_mat := StandardMaterial3D.new()
	grass_mat.albedo_color = Color(0.24, 0.56, 0.22, 1)
	mesh_inst.set_surface_override_material(0, grass_mat)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(360, 1.0, 360)
	col.shape = shape
	col.position = Vector3(0, -0.5, 0)

	ground.add_child(mesh_inst)
	ground.add_child(col)
	add_child(ground)

	# Asphalt cross-roads for crisp clarity
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.18, 0.19, 0.21, 1)
	for axis in [Vector3(12, 0.04, 340), Vector3(340, 0.04, 12)]:
		var road := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = axis
		road.mesh = box
		road.set_surface_override_material(0, road_mat)
		road.position = Vector3(0, 0.02, 0)
		add_child(road)

func _build_buildings_and_barrels() -> void:
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.84, 0.78, 0.66, 1)
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.75, 0.28, 0.22, 1)

	var spots: Array[Vector3] = [
		Vector3(24, 0, 24), Vector3(-28, 0, 22),
		Vector3(26, 0, -28), Vector3(-24, 0, -26),
		Vector3(55, 0, 14), Vector3(-55, 0, -18)
	]
	for pos in spots:
		var bldg := StaticBody3D.new()
		var body_mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(10, 5.5, 10)
		body_mesh.mesh = box
		body_mesh.position = Vector3(0, 2.75, 0)
		body_mesh.set_surface_override_material(0, wall_mat)

		var roof := MeshInstance3D.new()
		var rbox := BoxMesh.new()
		rbox.size = Vector3(10.6, 0.5, 10.6)
		roof.mesh = rbox
		roof.position = Vector3(0, 5.75, 0)
		roof.set_surface_override_material(0, roof_mat)

		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(10, 6.0, 10)
		col.shape = shape
		col.position = Vector3(0, 3.0, 0)

		bldg.add_child(body_mesh)
		bldg.add_child(roof)
		bldg.add_child(col)
		bldg.position = pos
		add_child(bldg)

		# Explosive Red Barrel beside each building
		if FeatureFlags.is_enabled("destructible_doors_barrels"):
			_spawn_barrel(pos + Vector3(6.2, 0.65, 2.0))

func _spawn_barrel(pos: Vector3) -> void:
	var barrel := StaticBody3D.new()
	barrel.add_to_group("explosive_barrels")
	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.45
	cyl.bottom_radius = 0.45
	cyl.height = 1.3
	mesh_inst.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.88, 0.14, 0.14, 1)
	mesh_inst.set_surface_override_material(0, mat)
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.45
	shape.height = 1.3
	col.shape = shape
	barrel.add_child(mesh_inst)
	barrel.add_child(col)
	barrel.position = pos
	add_child(barrel)

func _build_multimesh_trees() -> void:
	# MultiMeshInstance3D renders 80 trees in 1 draw call for zero lag!
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 80
	var cone := CylinderMesh.new()
	cone.top_radius = 0.2
	cone.bottom_radius = 1.8
	cone.height = 5.5
	mm.mesh = cone

	for i in 80:
		var angle := randf() * TAU
		var dist := randf_range(28.0, 150.0)
		var pos := Vector3(cos(angle) * dist, 2.75, sin(angle) * dist)
		mm.set_instance_transform(i, Transform3D(Basis(), pos))

	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.42, 0.16, 1)
	mmi.material_override = mat
	add_child(mmi)

func _build_billboards() -> void:
	var positions: Array[Vector3] = [Vector3(10, 0, -18), Vector3(-12, 0, 18)]
	for pos in positions:
		var board := Node3D.new()
		board.position = pos

		var pole := MeshInstance3D.new()
		var pmesh := CylinderMesh.new()
		pmesh.top_radius = 0.2
		pmesh.bottom_radius = 0.25
		pmesh.height = 5.0
		pole.mesh = pmesh
		pole.position = Vector3(0, 2.5, 0)

		var screen := MeshInstance3D.new()
		screen.name = "Screen"
		var smesh := BoxMesh.new()
		smesh.size = Vector3(7.5, 3.6, 0.3)
		screen.mesh = smesh
		screen.position = Vector3(0, 5.2, 0)

		var lbl := Label3D.new()
		lbl.name = "BillboardText"
		lbl.position = Vector3(0, 5.2, 0.2)
		lbl.font_size = 42
		lbl.modulate = Color(1, 1, 1, 1)

		board.add_child(pole)
		board.add_child(screen)
		board.add_child(lbl)
		add_child(board)
		ad_manager.register_billboard(board)

func _spawn_vehicles() -> void:
	var jeep := CharacterBody3D.new()
	jeep.set_script(VehicleScript)
	jeep.vehicle_name = "Sher 4x4"
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(2.0, 1.2, 3.8)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.28, 0.2, 1)
	mesh.set_surface_override_material(0, mat)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	col.shape = shape
	jeep.add_child(mesh)
	jeep.add_child(col)
	jeep.position = Vector3(8, 1.0, 8)
	add_child(jeep)

func _spawn_bots(count: int) -> void:
	for i in count:
		var bot := CharacterBody3D.new()
		bot.set_script(SmartBotScript)
		var mesh := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.38
		cap.height = 1.65
		mesh.mesh = cap
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.75, 0.28, 0.22, 1)
		mesh.set_surface_override_material(0, mat)
		var col := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = 0.38
		shape.height = 1.65
		col.shape = shape
		bot.add_child(mesh)
		bot.add_child(col)
		var ang := (float(i) / count) * TAU
		bot.position = Vector3(cos(ang) * 35.0, 1.2, sin(ang) * 35.0)
		add_child(bot)
