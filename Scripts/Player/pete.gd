extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var sprint_speed: float = 7.0

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	# 1. Read the keys as a direction (left/right, forward/back)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# 2. Turn it 45° so W moves "up the screen" in the isometric view
	var direction := Vector3(input.x, 0, input.y).rotated(Vector3.UP, deg_to_rad(45))

	# 3. Walk or sprint
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	# 4. Gravity, so Pete stays on the floor
	if not is_on_floor():
		velocity.y -= 9.8 * delta

	# 5. Move, sliding along walls instead of passing through them
	move_and_slide()
