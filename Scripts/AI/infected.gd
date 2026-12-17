extends CharacterBody3D

@export var patrol_points: Array[Node3D] = []   # where to walk, in order
@export var walk_speed: float = 2.0
@export var wait_time: float = 1.5               # pause at each point

var _current_point := 0
var _wait_timer := 0.0

func _physics_process(delta: float) -> void:
	if patrol_points.is_empty():
		return

	if _wait_timer > 0.0:
		# Standing still at a patrol point
		_wait_timer -= delta
		velocity.x = 0
		velocity.z = 0
	else:
		var target := patrol_points[_current_point].global_position
		var to_target := target - global_position
		to_target.y = 0

		if to_target.length() < 0.3:
			# Arrived: pick the next point (and loop back to the first)
			_current_point = (_current_point + 1) % patrol_points.size()
			_wait_timer = wait_time
		else:
			# Walk towards the point and face it
			var dir := to_target.normalized()
			velocity.x = dir.x * walk_speed
			velocity.z = dir.z * walk_speed
			look_at(global_position + dir, Vector3.UP)

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
