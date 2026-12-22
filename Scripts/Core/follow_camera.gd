extends Camera3D

@export var target: Node3D           # who to follow (Pete)
@export var follow_speed: float = 5.0

@export var offset := Vector3(15, 15, 15)   # always sit this far from Pete

func _ready() -> void:
	# Jump straight to Pete at the start, wherever he spawns
	if target:
		global_position = target.global_position + offset

func _process(delta: float) -> void:
	if target == null:
		return
	# Glide smoothly towards the spot above Pete instead of snapping
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, follow_speed * delta)
