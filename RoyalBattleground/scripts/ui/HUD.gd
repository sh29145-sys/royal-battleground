extends Control
## Full PUBG + Free Fire Touch HUD: Joystick, Combat Buttons, Desi Funny Quick-Chat, Kill Feed & Auto-Reel Alerts.

@export var player_path: NodePath
@onready var player: Node = get_node_or_null(player_path)

@onready var alive_label: Label = $TopBar/AliveLabel
@onready var kill_feed: Label = $TopBar/KillFeed
@onready var hp_bar: ProgressBar = $BottomBar/HPBar
@onready var ammo_label: Label = $BottomBar/AmmoLabel
@onready var gloo_btn: Button = $RightButtons/Grid/GlooBtn
@onready var reel_banner: Label = $ReelBanner
@onready var quick_chat_panel: PanelContainer = $QuickChatPanel
@onready var joy_bg: Panel = $JoystickArea

var _joy_touch_index: int = -1
var _joy_center: Vector2 = Vector2.ZERO

const FUNNY_QUOTES: Array[String] = [
	"भाई जल्दी बचा ले, वरना मेरी पेटी बन जाएगी!",
	"अरे ग्लू वॉल लगा दे, गोलियों की बारिश हो रही है!",
	"मेडकिट दे दे यार, ऊपर का टिकट कटने वाला है!",
	"अरे भाई-भाई-भाई! सिस्टम हिला दिया!",
	"चलो घुस जाते हैं, जो होगा देखा जाएगा!"
]

func _ready() -> void:
	quick_chat_panel.visible = false
	reel_banner.visible = false
	if not player:
		player = get_tree().get_first_node_in_group("player")
	if player:
		player.hp_changed.connect(_on_hp_changed)
		player.ammo_changed.connect(_on_ammo_changed)
		player.kill_scored.connect(_on_kill_scored)
	_update_alive()

func _process(_delta: float) -> void:
	_update_alive()

func _update_alive() -> void:
	var bots_left := get_tree().get_nodes_in_group("bots").size()
	alive_label.text = "ALIVE: %d / 100  •  %s" % [bots_left + 1, GameState.selected_mode.split(" ")[0]]

func _on_hp_changed(new_hp: float, max_hp: float) -> void:
	hp_bar.max_value = max_hp
	hp_bar.value = new_hp

func _on_ammo_changed(in_mag: int, reserve: int) -> void:
	ammo_label.text = "M416  %d / %d" % [in_mag, reserve]

func _on_kill_scored(victim: String, is_hs: bool, method: String) -> void:
	kill_feed.text = "🎯 %s eliminated %s (%s)" % [GameState.player_name, victim, method]
	if is_hs or method == "Inspect-to-Kill":
		reel_banner.text = "🎬 9:16 %s Reel Ready! (1-Click WhatsApp/Insta Share)" % method
		reel_banner.visible = true
		await get_tree().create_timer(3.0).timeout
		if is_instance_valid(reel_banner):
			reel_banner.visible = false

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and joy_bg.get_global_rect().has_point(event.position) and _joy_touch_index == -1:
			_joy_touch_index = event.index
			_joy_center = joy_bg.get_global_rect().get_center()
		elif not event.pressed and event.index == _joy_touch_index:
			_joy_touch_index = -1
			if player:
				player.touch_move_vec = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == _joy_touch_index:
		var delta_v: Vector2 = (event.position - _joy_center) / 60.0
		if delta_v.length() > 1.0:
			delta_v = delta_v.normalized()
		if player:
			player.touch_move_vec = delta_v

func _on_fire_pressed() -> void:
	if player: player.action_fire()

func _on_scope_pressed() -> void:
	if player: player.action_scope()

func _on_reload_pressed() -> void:
	if player: player.action_reload()

func _on_jump_pressed() -> void:
	if player: player.action_jump()

func _on_crouch_pressed() -> void:
	if player: player.action_crouch()

func _on_prone_pressed() -> void:
	if player: player.action_prone()

func _on_peek_l_pressed() -> void:
	if player: player.action_peek(-1)

func _on_peek_r_pressed() -> void:
	if player: player.action_peek(1)

func _on_gloo_pressed() -> void:
	if player:
		player.action_gloo_wall()
		gloo_btn.text = "🧱 Gloo (%d)" % player.gloo_walls

func _on_hook_pressed() -> void:
	if player: player.action_grappling_hook()

func _on_inspect_pressed() -> void:
	if player: player.action_inspect()

func _on_quick_chat_pressed() -> void:
	quick_chat_panel.visible = not quick_chat_panel.visible

func _on_funny_quote_pressed() -> void:
	var q := FUNNY_QUOTES[randi() % FUNNY_QUOTES.size()]
	kill_feed.text = "🎙️ %s: \"%s\"" % [GameState.player_name, q]
	quick_chat_panel.visible = false

func _on_lobby_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Lobby.tscn")
