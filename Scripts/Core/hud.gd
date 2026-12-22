extends CanvasLayer

@export var game_manager: Node
@export var awareness_smoothing_speed: float = 8.0

const _CALM_COLOR: Color = Color(0.88, 0.91, 0.93, 1.0)
const _ALERT_COLOR: Color = Color(1.0, 0.62, 0.12, 1.0)
const _HUNTING_COLOR: Color = Color(0.9, 0.1, 0.15, 1.0)

@onready var _objective_label: Label = $ObjectiveLabel
@onready var _timer_label: Label = $TimerLabel
@onready var _awareness_bar: ProgressBar = $AwarenessBar
@onready var _awareness_status_label: Label = $AwarenessStatusLabel

var _awareness_fill_style: StyleBoxFlat = StyleBoxFlat.new()
var _target_awareness: float = 0.0
var _displayed_awareness: float = 0.0

func _ready() -> void:
	_configure_awareness_bar()
	Hive.awareness_changed.connect(_on_awareness_changed)
	_target_awareness = clampf(Hive.awareness, 0.0, 100.0)
	_displayed_awareness = _target_awareness
	_awareness_bar.value = _displayed_awareness
	_update_awareness_status(_target_awareness)

	if game_manager == null:
		push_warning("[HUD] Game Manager is not assigned")
		return

	game_manager.connect("objective_changed", _on_objective_changed)
	game_manager.connect("time_changed", _on_time_changed)

func _process(delta: float) -> void:
	var lerp_weight: float = clampf(1.0 - exp(-awareness_smoothing_speed * delta), 0.0, 1.0)
	_displayed_awareness = lerpf(_displayed_awareness, _target_awareness, lerp_weight)
	_awareness_bar.value = _displayed_awareness

func _on_objective_changed(text: String) -> void:
	_objective_label.text = text

func _on_awareness_changed(value: float) -> void:
	var new_awareness: float = clampf(value, 0.0, 100.0)
	if new_awareness < _target_awareness:
		# A drop marks a reset, so the new run starts cleanly at zero.
		_displayed_awareness = new_awareness
		_awareness_bar.value = new_awareness
	_target_awareness = new_awareness
	_update_awareness_status(new_awareness)

func _configure_awareness_bar() -> void:
	var background_style: StyleBoxFlat = StyleBoxFlat.new()
	background_style.bg_color = Color(0.08, 0.09, 0.1, 0.94)
	_awareness_fill_style.bg_color = _CALM_COLOR
	_awareness_bar.add_theme_stylebox_override("background", background_style)
	_awareness_bar.add_theme_stylebox_override("fill", _awareness_fill_style)

func _update_awareness_status(value: float) -> void:
	if value >= 67.0:
		_awareness_status_label.text = "HUNTING"
		_awareness_fill_style.bg_color = _HUNTING_COLOR
	elif value >= 34.0:
		_awareness_status_label.text = "ALERT"
		_awareness_fill_style.bg_color = _ALERT_COLOR
	else:
		_awareness_status_label.text = "CALM"
		_awareness_fill_style.bg_color = _CALM_COLOR

func _on_time_changed(seconds_left: float) -> void:
	var total_seconds: int = maxi(ceili(seconds_left), 0)
	var minutes: int = floori(float(total_seconds) / 60.0)
	var seconds: int = total_seconds % 60
	_timer_label.text = "%02d:%02d" % [minutes, seconds]
	if seconds_left <= 30.0:
		_timer_label.add_theme_color_override("font_color", Color(1.0, 0.18, 0.18, 1.0))
	else:
		_timer_label.add_theme_color_override("font_color", Color.WHITE)