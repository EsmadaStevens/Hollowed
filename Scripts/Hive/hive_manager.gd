extends Node

# A "signal" is a broadcast: anyone listening hears it at the same moment
signal sighting_reported(position: Vector3, reporter: Node)

var last_known_position := Vector3.ZERO
var reports_sent := 0                     # we'll use this for the Scouting Report later

func report_sighting(position: Vector3, reporter: Node) -> void:
	last_known_position = position
	reports_sent += 1
	print("[HIVE] ", reporter.name, " reported Pete at ", position.round())
	sighting_reported.emit(position, reporter)

signal noise_reported(position: Vector3, loudness: float)

var noises_made := 0                      # for the Scouting Report later

# Anything that makes a sound calls this. "loudness" = how far it carries, in metres
func report_noise(position: Vector3, loudness: float) -> void:
	noises_made += 1
	print("[HIVE] Noise at ", position.round(), " (carries ", loudness, " m)")
	_show_ripple(position, loudness)
	noise_reported.emit(position, loudness)

# A ring that spreads out exactly as far as the sound carries, so players can SEE the danger
func _show_ripple(position: Vector3, loudness: float) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.95
	torus.outer_radius = 1.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 1, 1, 0.8)
	torus.material = mat
	ring.mesh = torus
	get_tree().current_scene.add_child(ring)
	ring.global_position = position + Vector3.UP * 0.1
	ring.scale = Vector3(0.2, 1, 0.2)

	# Grow the ring to the full hearing range while fading it out
	var tween := ring.create_tween()
	tween.set_parallel(true)
	tween.tween_property(ring, "scale", Vector3(loudness, 1, loudness), 0.8)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.8)
	tween.chain().tween_callback(ring.queue_free)
