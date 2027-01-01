extends CanvasLayer

const GAME_SCENE_PATH: String = "res://Scenes/main.tscn"

@onready var _prompt: Label = $Content/BeginPrompt

var _starting: bool = false

func _ready() -> void:
	var pulse: Tween = create_tween().set_loops()
	pulse.tween_property(_prompt, "modulate:a", 0.45, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(_prompt, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if _starting or not event.is_action_pressed("restart"):
		return

	_starting = true
	get_viewport().set_input_as_handled()
	var change_error: Error = get_tree().change_scene_to_file(GAME_SCENE_PATH)
	if change_error != OK:
		_starting = false
		push_error("[GAME] Could not start gameplay: %s" % error_string(change_error))