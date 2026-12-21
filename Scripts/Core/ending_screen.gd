extends CanvasLayer

# Each ending is a short list of lines, shown one after another
const ENDINGS := {
	"caught": [
		"[ radio static ]",
		"RADIO: Pete? Can you hear me? Will you make it to the extraction point?",
		"PETE: I'm on my way.",
		"HOLLOWED",
		],
	"left_behind": [
		"[ DETONATION ]",
		"RADIO: Pete? Pete, come in.",
		"RADIO: ...Pete?",
		"[ static ]",
		"LEFT BEHIND",
		],
	"extracted": [
		"RESCUE TEAM: We've got you, Pete. You're safe now.",
		"[ Pete's radio crackles ]",
		"RESCUE TEAM: Here, let me turn that off for you.",
		"EXTRACTED",
		],
	}

@export var seconds_per_line: float = 2.5

@onready var _dialogue: Label = $Dialogue
@onready var _prompt: Label = $Prompt

var _lines: Array = []
var _skipped := false
var _can_restart := false

func _ready() -> void:
	visible = false                       # hidden until an ending happens

func play(ending: String) -> void:
	visible = true
	get_tree().paused = true              # freeze the game behind the screen
	_lines = ENDINGS[ending]
	_dialogue.text = ""
	_prompt.text = "SPACE to skip"
	for line in _lines:
		if _skipped:
			return
		_dialogue.text += line + "\n\n"
		await get_tree().create_timer(seconds_per_line).timeout
	_finish()

func _finish() -> void:
	_dialogue.text = "\n\n".join(PackedStringArray(_lines))   # show every line at once
	_prompt.text = "Press SPACE to try again"
	_can_restart = true

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("restart"):
		return
	if _can_restart:
		get_tree().paused = false         # unfreeze BEFORE restarting, or the new run starts frozen
		get_tree().reload_current_scene()
	else:
		_skipped = true                   # first press: skip to the end
		_finish()
