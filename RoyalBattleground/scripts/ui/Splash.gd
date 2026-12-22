extends Control
## Studio Splash Screen ("Developer by Saddam") + Pre-warm Loading Screen with Pro Tips.

@onready var studio_panel: Control = $StudioPanel
@onready var loading_panel: Control = $LoadingPanel
@onready var progress_bar: ProgressBar = $LoadingPanel/VBox/ProgressBar
@onready var tip_label: Label = $LoadingPanel/VBox/TipLabel
@onready var status_label: Label = $LoadingPanel/VBox/StatusLabel

const PRO_TIPS: Array[String] = [
	"💡 टिप: दौड़ते समय Crouch दबाकर Tactical Slide करें!",
	"💡 टिप: गोली चलते ही तुरंत Gloo Wall लगाकर कवर लें!",
	"💡 टिप: ऊँची छत पर चढ़ने के लिए Grappling Hook का इस्तेमाल करें!",
	"💡 टिप: 60 सेकंड एक जगह छुपने पर रडार पर आपकी लोकेशन दिख सकती है!",
	"💡 टिप: बिना इंटरनेट के भी Offline Mode में पूरा 20-मिनट का मैच खेलें!",
	"💡 टिप: 100% Zero Pay-to-Win — यहाँ सिर्फ आपकी स्किल से जीत होती है!"
]

var _elapsed: float = 0.0
var _phase: int = 0

func _ready() -> void:
	studio_panel.visible = true
	loading_panel.visible = false
	tip_label.text = PRO_TIPS[randi() % PRO_TIPS.size()]

func _process(delta: float) -> void:
	_elapsed += delta
	if _phase == 0:
		if _elapsed >= 1.8:
			_phase = 1
			_elapsed = 0.0
			studio_panel.visible = false
			loading_panel.visible = true
	elif _phase == 1:
		var pct := clampf((_elapsed / 1.4) * 100.0, 0.0, 100.0)
		progress_bar.value = pct
		if pct < 40.0:
			status_label.text = "Pre-loading Shaders & 3D Audio..."
		elif pct < 80.0:
			status_label.text = "Syncing Admin Feature Flags..."
		else:
			status_label.text = "Entering Royal Battleground..."
		if _elapsed >= 1.5:
			_phase = 2
			get_tree().change_scene_to_file("res://scenes/Lobby.tscn")
