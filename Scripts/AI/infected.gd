extends CharacterBody3D

@export var patrol_points: Array[Node3D] = []
@export var walk_speed: float = 2.0
@export var wait_time: float = 1.5

# NEW: vision settings
@export var player: Node3D
@export var view_distance: float = 8.0
@export var view_angle: float = 90.0        # total width of the cone, in degrees

@onready var alert: Label3D = $Alert        # NEW: the "!" above the head

var _current_point := 0
var _wait_timer := 0.0

func _physics_process(delta: float) -> void:
	_patrol(delta)

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()

	# NEW: show "!" when Pete is in sight
	alert.visible = can_see_player()

func _patrol(delta: float) -> void:
	if patrol_points.is_empty():
		return

	if _wait_timer > 0.0:
		_wait_timer -= delta
		velocity.x = 0
		velocity.z = 0
		return

	var target := patrol_points[_current_point].global_position
	var to_target := target - global_position
	to_target.y = 0

	if to_target.length() < 0.3:
		_current_point = (_current_point + 1) % patrol_points.size()
		_wait_timer = wait_time
	else:
		var dir := to_target.normalized()
		velocity.x = dir.x * walk_speed
		velocity.z = dir.z * walk_speed
		look_at(global_position + dir, Vector3.UP)

# NEW: the three vision checks
func can_see_player() -> bool:
	if player == null:
		return false

	var eye := global_position + Vector3.UP * 1.5
	var target := player.global_position + Vector3.UP * 1.0
	var to_player := target - eye

	# 1. Close enough?
	if to_player.length() > view_distance:
		return false

	# 2. Inside the cone in front of me?
	var forward := -global_transform.basis.z
	var flat := Vector3(to_player.x, 0, to_player.z).normalized()
	if rad_to_deg(forward.angle_to(flat)) > view_angle / 2.0:
		return false

	# 3. Any wall in the way? Fire an invisible line from my eyes to Pete
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.exclude = [get_rid()]              # don't let the line hit my own body
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit["collider"] == player
