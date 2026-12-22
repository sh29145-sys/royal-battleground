extends Control
## Military Hangar Lobby: Mode Selector, Friends/Squad, Custom Room Rules, Referral, Settings & 3D Preview.

@onready var profile_label: Label = $TopBar/HBox/ProfileLabel
@onready var coins_label: Label = $TopBar/HBox/CoinsLabel
@onready var mode_option: OptionButton = $RightPanel/VBox/ModeOption
@onready var matching_label: Label = $RightPanel/VBox/MatchingLabel
@onready var friends_box: VBoxContainer = $LeftPanel/VBox/FriendsList
@onready var modal_panel: PanelContainer = $ModalPanel
@onready var modal_title: Label = $ModalPanel/VBox/ModalTitle
@onready var modal_body: RichTextLabel = $ModalPanel/VBox/ModalBody
@onready var preview_soldier: Node3D = $HangarViewport/SubViewport/HangarWorld/SoldierPreview

var _is_matching: bool = false
var _match_timer: float = 0.0
var _dragging_preview: bool = false

func _ready() -> void:
	modal_panel.visible = false
	matching_label.text = ""
	_refresh_header()
	_populate_modes()
	_populate_friends()

func _refresh_header() -> void:
	profile_label.text = "👤 %s (%s) • %s • Merit: %d" % [
		GameState.player_name, GameState.player_id, GameState.rank_tier, GameState.merit_score
	]
	coins_label.text = "🪙 %d Coins  |  📶 24ms" % GameState.battle_coins

func _populate_modes() -> void:
	mode_option.clear()
	mode_option.add_item("Battle Royale (20 Min • 20 Real + 80 Bots)")
	mode_option.add_item("Offline Survival (0 Data • 99 Smart Bots)")
	mode_option.add_item("Clash Squad (4v4 • 8 Min)")
	mode_option.add_item("Free Custom Room (Pro Ruleset)")

func _populate_friends() -> void:
	for child in friends_box.get_children():
		child.queue_free()
	for f in GameState.friends_list:
		var lbl := Label.new()
		lbl.text = "• %s (%s) [%s]" % [f["name"], f["id"], f["status"]]
		friends_box.add_child(lbl)

func _process(delta: float) -> void:
	if _is_matching:
		_match_timer += delta
		var joined := clampi(int(20.0 + _match_timer * 28.0), 20, 100)
		matching_label.text = "Matching... Joined %d / 100 (%.1fs)" % [joined, _match_timer]
		if _match_timer >= 2.2:
			_is_matching = false
			get_tree().change_scene_to_file("res://scenes/Map.tscn")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_dragging_preview = event.pressed
	elif event is InputEventMouseMotion and _dragging_preview and preview_soldier:
		preview_soldier.rotate_y(event.relative.x * 0.01)

func _on_start_pressed() -> void:
	var idx := mode_option.selected
	GameState.selected_mode = mode_option.get_item_text(idx)
	GameState.is_offline_match = (idx == 1)
	if idx == 2:
		GameState.match_duration_sec = 480.0
	else:
		GameState.match_duration_sec = 1200.0
	_is_matching = true
	_match_timer = 0.0

func _on_cancel_match_pressed() -> void:
	_is_matching = false
	matching_label.text = "Matchmaking Cancelled."

func _on_invite_skin_pressed() -> void:
	_show_modal(
		"🎁 Invite Friend & Get Free Gun Skin",
		"अपना Direct APK लिंक दोस्तों को WhatsApp पर भेजें:\n[b]%s[/b]\n\n" % GameState.APK_SHARE_URL +
		"• 1 दोस्त के खेलने पर: 500 Battle Coins\n" +
		"• 3 दोस्तों के खेलने पर: [b]Royal Gold M416 Skin (100% Free, Zero Pay-to-Win!)[/b]\n\n" +
		"आपके वर्तमान Invites: %d / 3" % GameState.referral_count
	)

func _on_custom_room_pressed() -> void:
	_show_modal(
		"🎛️ Free Custom Room — Pro Ruleset",
		"• Unlimited Gloo Wall: %s\n• Only Headshot Mode: %s\n• Only Sniper Mode: %s\n• Zone Speed: %.1fx\n• Fall Damage: %s\n\n" % [
			str(GameState.custom_room_rules["unlimited_gloo_wall"]),
			str(GameState.custom_room_rules["only_headshot"]),
			str(GameState.custom_room_rules["only_sniper"]),
			GameState.custom_room_rules["zone_speed_multiplier"],
			str(GameState.custom_room_rules["fall_damage"])
		] + "Play Store के बिना भी सभी दोस्तों के साथ 100% फ्री Custom Room!"
	)

func _on_features_guide_pressed() -> void:
	var active_count := 0
	for k in FeatureFlags.flags.keys():
		if typeof(FeatureFlags.flags[k]) == TYPE_BOOL and FeatureFlags.flags[k]:
			active_count += 1
	_show_modal(
		"🔥 Royal Battleground Features (%d Active)" % active_count,
		"• Offline Mode • Zero Pay-to-Win • Dynamic Weather\n" +
		"• Slow-Mo Kill-Cam • 9:16 Winning Dance & Headshot Reels\n" +
		"• Grappling Hook • Tactical Slide • Finisher Move\n" +
		"• Anti-Camper Radar • Most Wanted Bounty • 1v1 Gulag\n" +
		"• Revival Drone • Thermal Scope • Desi Funny Quick-Chat"
	)

func _on_settings_pressed() -> void:
	_show_modal(
		"⚙️ Settings & Developer Credits",
		"• Controls: %s Claw (Multi-Touch Custom HUD)\n• Scope / Peek: %s | Gyro: %s\n• Graphics: %s | FPS: %d | Aim Assist: %s\n• Language: %s\n\n" % [
			GameState.settings["claw_preset"],
			GameState.settings["scope_mode"],
			GameState.settings["gyroscope"],
			GameState.settings["graphics_quality"],
			GameState.settings["fps_limit"],
			GameState.settings["aim_assist"],
			GameState.settings["language"]
		] + "[b]Founder & Developer: Saddam[/b]\nRoyal Battleground v1.0 (Android APK Ready)"
	)

func _show_modal(title: String, body: String) -> void:
	modal_title.text = title
	modal_body.text = body
	modal_panel.visible = true

func _on_close_modal_pressed() -> void:
	modal_panel.visible = false
