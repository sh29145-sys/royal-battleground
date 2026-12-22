extends Node
## Manages Dynamic Hoarding Billboards (including Founder's Billboard) and Vehicle Ad Slots.

var _billboards: Array[Node3D] = []

func register_billboard(board: Node3D) -> void:
	_billboards.append(board)
	_apply_billboard_state(board)

func refresh_all_billboards() -> void:
	for board in _billboards:
		if is_instance_valid(board):
			_apply_billboard_state(board)

func _apply_billboard_state(board: Node3D) -> void:
	var label_3d := board.get_node_or_null("BillboardText") as Label3D
	var screen_mesh := board.get_node_or_null("Screen") as MeshInstance3D
	if not label_3d or not screen_mesh:
		return

	var mat := StandardMaterial3D.new()
	if FeatureFlags.is_enabled("founder_billboard_enabled"):
		# Founder's Photo mode: ONLY show the special welcome text when Founder Photo is active
		label_3d.text = GameState.FOUNDER_BILLBOARD_TEXT
		label_3d.visible = true
		mat.albedo_color = Color(0.95, 0.68, 0.15, 1)
	elif FeatureFlags.is_enabled("dynamic_hoarding_ads"):
		# Third-party / Company Ad mode: Founder text MUST NOT appear
		label_3d.text = "SPONSORED AD SLOT"
		label_3d.visible = true
		mat.albedo_color = Color(0.15, 0.45, 0.85, 1)
	else:
		# Default fallback hoarding
		label_3d.text = "ROYAL BATTLEGROUND"
		label_3d.visible = true
		mat.albedo_color = Color(0.2, 0.24, 0.3, 1)
	screen_mesh.set_surface_override_material(0, mat)
