extends Node3D

# Shows a 3D character on top of a moving body (Pete now, the infected later).
# It never moves the body. It only watches how fast the parent is going,
# then turns the model and picks the matching animation.

@export var run_above_speed: float = 5.0      # faster than this = run animation
@export var turn_speed: float = 12.0          # how quickly the model turns to face its direction
@export var casts_shadow: bool = false        # off for Pete, because his own light would make a dark disc
@export var outline_width: float = 0.018      # 0 = no outline
@export var outline_color: Color = Color(0.03, 0.02, 0.03)
@export var faces_movement: bool = true       # off for the infected: their own script already turns them

@export_group("Hollowed")
@export var hollowed: bool = false            # remembers being human, but gets it slightly wrong
@export var hunch_degrees: float = 16.0       # how far the back bends forward
@export var head_tilt_degrees: float = 48.0   # further than a neck should go
@export var seconds_between_tilts: float = 5.0
@export var hive_flare_color: Color = Color(1.0, 0.1, 0.14)   # outline colour while the Hive is talking

# How fast each animation's feet move at normal speed, in metres per second.
# We speed the animation up or down so the feet roughly match the ground.
const WALK_FEET_SPEED := 1.9
const RUN_FEET_SPEED := 4.2

@onready var _body: CharacterBody3D = get_parent() as CharacterBody3D
@onready var _anim: AnimationPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer

var _skeleton: Skeleton3D
var _tilt := 0.0                # where the head is now
var _tilt_target := 0.0         # where it wants to be
var _tilt_timer := 0.0
var _outlines: Array[StandardMaterial3D] = []
var _flare := 0.0               # 1 = the Hive is speaking through this body, fades back to 0
var _breath := randf() * TAU    # each one pulses in its own time

func _ready() -> void:
	# Run after the AnimationPlayer, so our changes land on top of the animation
	process_priority = 10
	_skeleton = find_child("Skeleton3D", true, false) as Skeleton3D
	_tilt_timer = randf_range(1.0, seconds_between_tilts)
	if not faces_movement:
		rotation.y = PI         # the model faces +Z, but Godot bodies look towards -Z
	if hollowed:
		Hive.sighting_reported.connect(_on_hive_speaks)
	for clip: String in ["idle", "walk", "run"]:
		_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_anim.play("idle")
	for node: Node in find_children("*", "MeshInstance3D", true, false):
		_prepare_mesh(node as MeshInstance3D)

func _process(delta: float) -> void:
	if _body == null:
		return
	if hollowed:
		_act_hollowed(delta)
		_update_outline(delta)
	var move := Vector3(_body.velocity.x, 0.0, _body.velocity.z)
	var speed := move.length()

	if speed < 0.2:
		_play("idle", 1.0)
		return

	# Turn smoothly towards the direction of travel
	if faces_movement:
		var target_angle := atan2(move.x, move.z)
		global_rotation.y = lerp_angle(global_rotation.y, target_angle, minf(turn_speed * delta, 1.0))

	if speed > run_above_speed:
		_play("run", clampf(speed / RUN_FEET_SPEED, 0.8, 1.7))
	else:
		_play("walk", clampf(speed / WALK_FEET_SPEED, 0.6, 2.1))

func _play(clip: String, speed: float) -> void:
	_anim.speed_scale = speed
	if _anim.current_animation != clip:
		_anim.play(clip, 0.15)          # 0.15 s blend, so movements never snap

# A hunched back, and a head that sometimes snaps to one side and stays there
func _act_hollowed(delta: float) -> void:
	_tilt_timer -= delta
	if _tilt_timer <= 0.0:
		if _tilt_target == 0.0:
			_tilt_target = head_tilt_degrees * (1.0 if randf() < 0.5 else -1.0)
			_tilt_timer = randf_range(0.8, 1.8)
		else:
			_tilt_target = 0.0
			_tilt_timer = randf_range(0.6, 1.4) * seconds_between_tilts
	# Snaps over fast, drifts back slowly. People don't move like that.
	var pace := 420.0 if _tilt_target != 0.0 else 60.0
	_tilt = move_toward(_tilt, _tilt_target, pace * delta)
	_bend_bone("Chest", Vector3.RIGHT, hunch_degrees)
	_bend_bone("Head", Vector3.BACK, _tilt)

# One infected has reported Pete. The reporter flares at once,
# the others when the crimson pulse reaches them.
func _on_hive_speaks(_position: Vector3, reporter: Node) -> void:
	if reporter != _body:
		await get_tree().create_timer(0.6, false).timeout
	_flare = 1.0

# The outline breathes quietly, and flares crimson when the Hive speaks
func _update_outline(delta: float) -> void:
	_flare = move_toward(_flare, 0.0, delta * 0.9)
	_breath += delta * 2.2
	var width := outline_width * (1.0 + 0.18 * sin(_breath) + 1.3 * _flare)
	for outline: StandardMaterial3D in _outlines:
		outline.grow_amount = width
		outline.albedo_color = outline_color.lerp(hive_flare_color, _flare)

# Rotates one bone on top of whatever the animation is doing
func _bend_bone(bone_name: String, axis: Vector3, degrees: float) -> void:
	var bone := _skeleton.find_bone(bone_name)
	if bone < 0:
		return
	var pose := _skeleton.get_bone_pose_rotation(bone)
	_skeleton.set_bone_pose_rotation(bone, pose * Quaternion(axis, deg_to_rad(degrees)))

# Adds the dark comic-style outline: a slightly bigger copy, drawn inside out
func _prepare_mesh(mesh: MeshInstance3D) -> void:
	if not casts_shadow:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if outline_width <= 0.0:
		return
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.albedo_color = outline_color
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.grow = true
	outline.grow_amount = outline_width
	_outlines.append(outline)
	for i in mesh.mesh.get_surface_count():
		var material := mesh.mesh.surface_get_material(i).duplicate() as Material
		material.next_pass = outline
		mesh.set_surface_override_material(i, material)
