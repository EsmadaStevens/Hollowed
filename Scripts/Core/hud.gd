extends CanvasLayer

@export var game_manager: Node

@onready var _objective_label: Label = $ObjectiveLabel
@onready var _timer_label: Label = $TimerLabel

func _ready() -> void:
	if game_manager == null:
		push_warning("[HUD] Game Manager is not assigned")
		return

	game_manager.connect("objective_changed", _on_objective_changed)
	game_manager.connect("time_changed", _on_time_changed)

func _on_objective_changed(text: String) -> void:
	_objective_label.text = text

func _on_time_changed(seconds_left: float) -> void:
	var total_seconds: int = maxi(ceili(seconds_left), 0)
	var minutes: int = floori(float(total_seconds) / 60.0)
	var seconds: int = total_seconds % 60
	_timer_label.text = "%02d:%02d" % [minutes, seconds]
	if seconds_left <= 30.0:
		_timer_label.add_theme_color_override("font_color", Color(1.0, 0.18, 0.18, 1.0))
	else:
		_timer_label.add_theme_color_override("font_color", Color.WHITE)