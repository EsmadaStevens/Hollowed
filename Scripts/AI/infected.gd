extends CharacterBody3D

enum State { PATROL, CHASE, SEARCH, INVESTIGATE }   # NEW: INVESTIGATE

@export var patrol_points: Array[Node3D] = []
@export var walk_speed: float = 2.0
@export var chase_speed: float = 4.5
@export var investigate_speed: float = 3.0           # NEW
@export var wait_time: float = 1.5
@export var search_time: float = 4.0
@export var catch_distance: float = 1.2
@export var player: Node3D
@export var view_distance: float = 8.0
@export var view_angle: float = 90.0
@export var name_tag_text: String = ""      # e.g. "DR. VANCE" (leave empty for unnamed infected)
@export var radio_speaker: String = ""      # e.g. "VANCE": this body "speaks" when that name is on the radio
@export var name_tag_distance: float = 4.0  # how close Pete must be to read the tag
@export var model_scene: PackedScene = preload("res://Scenes/Infected/infected_model.tscn")

@onready var alert: Label3D = $Alert
@onready var agent: NavigationAgent3D = $NavigationAgent3D
@onready var name_tag: Label3D = $NameTag
@onready var radio_signal: Label3D = $RadioSignal


var state := State.PATROL
var last_known_position := Vector3.ZERO

var _current_point := 0
var _wait_timer := 0.0
var _search_timer := 0.0
var _report_cooldown := 0.0                           # NEW: don't spam the Hive every frame
var _stuck_timer := 0.0

func _ready() -> void:
	add_child(model_scene.instantiate())
	Hive.sighting_reported.connect(_on_hive_sighting)
	Hive.noise_reported.connect(_on_noise_heard)
	name_tag.text = name_tag_text
	name_tag.visible = false
	radio_signal.visible = false
	Radio.line_started.connect(_on_radio_line_started)
	Radio.line_finished.connect(_on_radio_line_finished)
# A gentle pulse so the signal catches the eye
	var pulse := create_tween().set_loops()
	pulse.tween_property(radio_signal, "scale", Vector3.ONE * 1.3, 0.4)
	pulse.tween_property(radio_signal, "scale", Vector3.ONE, 0.4)

func _physics_process(delta: float) -> void:
	_report_cooldown -= delta

	# Touching Pete ends the run with the "Hollowed" ending
	if player and global_position.distance_to(player.global_position) < catch_distance:
		get_tree().call_group("game_manager", "on_pete_caught", str(name))
		set_physics_process(false)
		return

	if can_see_player():
		if state != State.CHASE:
			Hive.record_detection(str(name))     # a NEW sighting, not one it's already chasing
		last_known_position = player.global_position
		state = State.CHASE
		# NEW: tell the Hive, at most once a second
		if _report_cooldown <= 0.0:
			Hive.report_sighting(last_known_position, self)
			_report_cooldown = 1.0

	match state:
		State.PATROL:
			_patrol(delta)
		State.CHASE:
			_chase()
		State.SEARCH:
			_search(delta)
		State.INVESTIGATE:
			_investigate()

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
	_update_alert()
	_update_name_tag()

# NEW: what to do when ANOTHER infected reports Pete
func _on_hive_sighting(reported_position: Vector3, reporter: Node) -> void:
	if reporter == self or state == State.CHASE:
		return
	# Show the message travelling through the Hive, then react
	await _show_pulse_from(reporter as Node3D)
	if state == State.CHASE:
		return                      # spotted Pete itself while waiting
	# Spread out: each infected searches a slightly different spot near the report
	var offset := Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
	last_known_position = NavigationServer3D.map_get_closest_point(
			agent.get_navigation_map(), reported_position + offset)
	state = State.INVESTIGATE

# Heard something? Go and look, if it was close enough
func _on_noise_heard(noise_position: Vector3, loudness: float) -> void:
	if state == State.CHASE:
		return                                   # busy chasing what I can see
	if global_position.distance_to(noise_position) > loudness:
		return                                   # too far away to hear it
	var offset := Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0))
	last_known_position = NavigationServer3D.map_get_closest_point(
			agent.get_navigation_map(), noise_position + offset)
	state = State.INVESTIGATE	

func _show_pulse_from(sender: Node3D) -> void:
	# Build a small glowing crimson orb in code
	var orb := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.2
	sphere.height = 0.4
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # ignores shadows, always bright
	glow.albedo_color = Color(0.9, 0.1, 0.15)
	sphere.material = glow
	orb.mesh = sphere
	get_tree().current_scene.add_child(orb)

	# Fly it from the sender's head to mine
	orb.global_position = sender.global_position + Vector3.UP * 2.0
	var tween := create_tween()
	tween.tween_property(orb, "global_position", global_position + Vector3.UP * 2.0, 0.6)
	await tween.finished
	orb.queue_free()

# NEW: walk to the reported spot, then search there
func _investigate() -> void:
	var arrived := _move_towards(last_known_position, investigate_speed)
	if arrived:
		state = State.SEARCH
		_search_timer = search_time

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

func _chase() -> void:
	var arrived := _move_towards(last_known_position, chase_speed)
	if arrived and not can_see_player():
		state = State.SEARCH
		_search_timer = search_time

func _search(delta: float) -> void:
	_stop()
	rotate_y(deg_to_rad(90) * delta)
	_search_timer -= delta
	if _search_timer <= 0.0:
		state = State.PATROL

func _move_towards(target: Vector3, speed: float) -> bool:
	# 1. Arrived? Judge by flat distance only (ignore height)
	var flat_distance := Vector2(target.x - global_position.x, target.z - global_position.z).length()
	if flat_distance < 0.6:
		_stop()
		return true

	# 2. Ask the pathfinder for a route
	agent.target_position = target
	agent.get_next_path_position()          # makes the agent calculate the route
	var path := agent.get_current_navigation_path()

	# 3. Pick the first point on the route that isn't where I'm already standing
	var next := target
	for point in path:
		if Vector2(point.x - global_position.x, point.z - global_position.z).length() > 0.3:
			next = point
			break

	# 4. Walk towards it and face it
	var dir := next - global_position
	dir.y = 0
	if dir.length() > 0.01:
		dir = dir.normalized()
		velocity.x = dir.x * speed * Hive.get_speed_multiplier()
		velocity.z = dir.z * speed * Hive.get_speed_multiplier()
		look_at(global_position + dir, Vector3.UP)

	# 5. Stuck check: trying to move but hardly moving (e.g. another infected in the way)
	if get_real_velocity().length() < 0.3:
		_stuck_timer += get_physics_process_delta_time()
		if _stuck_timer > 1.0:
			_stuck_timer = 0.0
			_stop()
			return true
	else:
		_stuck_timer = 0.0
	return false

func _stop() -> void:
	velocity.x = 0
	velocity.z = 0

func _update_alert() -> void:
	match state:
		State.CHASE:
			alert.visible = true
			alert.text = "!"
			alert.modulate = Color.YELLOW
		State.SEARCH:
			alert.visible = true
			alert.text = "?"
			alert.modulate = Color.YELLOW
		State.INVESTIGATE:
			alert.visible = true
			alert.text = "?"
			alert.modulate = Color(0.9, 0.1, 0.15)    # NEW: crimson = told by the Hive
		_:
			alert.visible = false

func can_see_player() -> bool:
	if player == null:
		return false
	var eye := global_position + Vector3.UP * 1.5
	var target := player.global_position + Vector3.UP * 1.0
	var to_player := target - eye
	if to_player.length() > view_distance * Hive.get_vision_multiplier():
		return false
	var forward := -global_transform.basis.z
	var flat := Vector3(to_player.x, 0, to_player.z).normalized()
	if rad_to_deg(forward.angle_to(flat)) > view_angle / 2.0:
		return false
	var query := PhysicsRayQueryParameters3D.create(eye, target)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit["collider"] == player

# The name only shows up close. From a distance he's just another infected.
func _update_name_tag() -> void:
	if name_tag_text == "" or player == null:
		return
	name_tag.visible = global_position.distance_to(player.global_position) < name_tag_distance

# When "my" voice is on the radio, show the signal over my body
func _on_radio_line_started(speaker: String, _text: String) -> void:
	radio_signal.visible = radio_speaker != "" and speaker == radio_speaker

func _on_radio_line_finished() -> void:
	radio_signal.visible = false
