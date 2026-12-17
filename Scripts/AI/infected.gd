extends CharacterBody3D

# The three moods
enum State { PATROL, CHASE, SEARCH }

@export var patrol_points: Array[Node3D] = []
@export var walk_speed: float = 2.0
@export var chase_speed: float = 4.5        # faster than Pete walks, slower than his sprint
@export var wait_time: float = 1.5
@export var search_time: float = 4.0         # how long it looks around before giving up

@export var player: Node3D
@export var view_distance: float = 8.0
@export var view_angle: float = 90.0

@onready var alert: Label3D = $Alert
@onready var agent: NavigationAgent3D = $NavigationAgent3D

var state := State.PATROL
var last_known_position := Vector3.ZERO      # where Pete was last SEEN, not where he is

var _current_point := 0
var _wait_timer := 0.0
var _search_timer := 0.0

func _physics_process(delta: float) -> void:
	# Eyes first: if it sees Pete, remember the spot and chase
	if can_see_player():
		last_known_position = player.global_position
		state = State.CHASE

	match state:
		State.PATROL:
			_patrol(delta)
		State.CHASE:
			_chase()
		State.SEARCH:
			_search(delta)

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
	_update_alert()

# ---------- PATROL: walk the route ----------
func _patrol(delta: float) -> void:
	if patrol_points.is_empty():
		_stop()
		return
	if _wait_timer > 0.0:
		_wait_timer -= delta
		_stop()
		return
	var arrived := _move_towards(patrol_points[_current_point].global_position, walk_speed)
	if arrived:
		_current_point = (_current_point + 1) % patrol_points.size()
		_wait_timer = wait_time

# ---------- CHASE: go to the last place Pete was seen ----------
func _chase() -> void:
	var arrived := _move_towards(last_known_position, chase_speed)
	if arrived and not can_see_player():
		state = State.SEARCH
		_search_timer = search_time

# ---------- SEARCH: stand and look around ----------
func _search(delta: float) -> void:
	_stop()
	rotate_y(deg_to_rad(90) * delta)          # slowly turn on the spot
	_search_timer -= delta
	if _search_timer <= 0.0:
		state = State.PATROL

# ---------- Helpers ----------
func _move_towards(target: Vector3, speed: float) -> bool:
	# Ask the pathfinder for the next step towards the target
	agent.target_position = target
	var next := agent.get_next_path_position()

	var flat_distance := Vector2(target.x - global_position.x, target.z - global_position.z).length()
	if agent.is_navigation_finished() or flat_distance < 0.6:
		_stop()
		return true                            # arrived

	var dir := next - global_position
	dir.y = 0
	if dir.length() > 0.01:
		dir = dir.normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		look_at(global_position + dir, Vector3.UP)
	return false

func _stop() -> void:
	velocity.x = 0
	velocity.z = 0

func _update_alert() -> void:
	match state:
		State.CHASE:
			alert.visible = true
			alert.text = "!"
		State.SEARCH:
			alert.visible = true
			alert.text = "?"
		_:
			alert.visible = false

func can_see_player() -> bool:
	if player == null:
		return false
	var eye := global_position + Vector3.UP * 1.5
	var target := player.global_position + Vector3.UP * 1.0
	var to_player := target - eye
	if to_player.length() > view_distance:
		return false
	var forward := -global_transform.basis.z
	var flat := Vector3(to_player.x, 0, to_player.z).normalized()
	if rad_to_deg(forward.angle_to(flat)) > view_angle / 2.0:
		return false
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit["collider"] == player
