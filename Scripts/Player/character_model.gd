extends Node3D

# Shows a 3D character on top of a moving body (Pete now, the infected later).
# It never moves the body. It only watches how fast the parent is going,
# then turns the model and picks the matching animation.

@export var run_above_speed: float = 5.0      # faster than this = run animation
@export var turn_speed: float = 12.0          # how quickly the model turns to face its direction
@export var casts_shadow: bool = false        # off for Pete, because his own light would make a dark disc
@export var outline_width: float = 0.018      # 0 = no outline
@export var outline_color: Color = Color(0.03, 0.02, 0.03)

# How fast each animation's feet move at normal speed, in metres per second.
# We speed the animation up or down so the feet roughly match the ground.
const WALK_FEET_SPEED := 1.9
const RUN_FEET_SPEED := 4.2

@onready var _body: CharacterBody3D = get_parent() as CharacterBody3D
@onready var _anim: AnimationPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer

func _ready() -> void:
	for clip: String in ["idle", "walk", "run"]:
		_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_anim.play("idle")
	for node: Node in find_children("*", "MeshInstance3D", true, false):
		_prepare_mesh(node as MeshInstance3D)

func _process(delta: float) -> void:
	if _body == null:
		return
	var move := Vector3(_body.velocity.x, 0.0, _body.velocity.z)
	var speed := move.length()

	if speed < 0.2:
		_play("idle", 1.0)
		return

	# Turn smoothly towards the direction of travel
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
	for i in mesh.mesh.get_surface_count():
		var material := mesh.mesh.surface_get_material(i).duplicate() as Material
		material.next_pass = outline
		mesh.set_surface_override_material(i, material)
