extends Area3D

@export var loudness: float = 10.0     # how far the crash carries, in metres
@export var cooldown: float = 2.0      # stops it firing every frame while you stand on it

var _cooldown_left := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_cooldown_left -= delta

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and _cooldown_left <= 0.0:
		_cooldown_left = cooldown
		Hive.report_noise(global_position, loudness)
