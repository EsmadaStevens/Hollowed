extends Camera3D

@export var target: Node3D           # who to follow (Pete)
@export var follow_speed: float = 5.0

var offset: Vector3

func _ready() -> void:
	# Remember how far the camera starts from Pete, and keep that distance
	if target:
		offset = global_position - target.global_position

func _process(delta: float) -> void:
	if target == null:
		return
	# Glide smoothly towards the spot above Pete instead of snapping
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, follow_speed * delta)
