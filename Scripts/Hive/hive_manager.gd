extends Node

# A "signal" is a broadcast: anyone listening hears it at the same moment
signal sighting_reported(position: Vector3, reporter: Node)

var last_known_position := Vector3.ZERO
var reports_sent := 0                     # we'll use this for the Scouting Report later

func report_sighting(position: Vector3, reporter: Node) -> void:
	add_awareness(10.0)
	last_known_position = position
	reports_sent += 1
	print("[HIVE] ", reporter.name, " reported Pete at ", position.round())
	sighting_reported.emit(position, reporter)
	log_event("transmission", {"from": reporter.name})

signal noise_reported(position: Vector3, loudness: float)

var noises_made := 0                      # for the Scouting Report later

# Anything that makes a sound calls this. "loudness" = how far it carries, in metres
func report_noise(position: Vector3, loudness: float) -> void:
	add_awareness(loudness * 0.25)
	noises_made += 1
	print("[HIVE] Noise at ", position.round(), " (carries ", loudness, " m)")
	_show_ripple(position, loudness)
	noise_reported.emit(position, loudness)
	log_event("noise", {"range": loudness})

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

signal awareness_changed(value: float)

@export var passive_rise_per_second: float = 0.4   # creeps up even if Pete is perfect
var awareness := 0.0                                 # 0 = calm, 100 = fully alerted

func _process(delta: float) -> void:
	add_awareness(passive_rise_per_second * delta)

func add_awareness(amount: float) -> void:
	awareness = clampf(awareness + amount, 0.0, 100.0)
	awareness_changed.emit(awareness)
	peak_awareness = maxf(peak_awareness, awareness)

# How much faster the infected move (1.0 = normal, 1.35 = at full awareness)
func get_speed_multiplier() -> float:
	return lerpf(1.0, 1.35, awareness / 100.0)

# How much further they see (1.0 = normal, 1.25 = at full awareness)
func get_vision_multiplier() -> float:
	return lerpf(1.0, 1.25, awareness / 100.0)

# A new run starts with a calm Hive
func reset() -> void:
	awareness = 0.0
	reports_sent = 0
	noises_made = 0
	awareness_changed.emit(awareness)
	events.clear()
	detections = 0
	peak_awareness = 0.0
	zones_visited.clear()
	current_zone = ""
	_run_start_msec = Time.get_ticks_msec()

# ---------- THE HIVE'S RECORD OF THIS RUN ----------
var events: Array = []                    # everything noticed, in order
var detections := 0                       # times an infected first spotted Pete
var peak_awareness := 0.0
var zones_visited: Array[String] = []     # Pete's route, room by room
var current_zone := ""
var _run_start_msec := 0

func log_event(type: String, details: Dictionary = {}) -> void:
	var entry := {"type": type, "time": snappedf((Time.get_ticks_msec() - _run_start_msec) / 1000.0, 0.1)}
	entry.merge(details)
	events.append(entry)

func record_zone(zone_name: String) -> void:
	current_zone = zone_name
	if zones_visited.is_empty() or zones_visited[-1] != zone_name:
		zones_visited.append(zone_name)
		log_event("zone", {"name": zone_name})

func record_detection(by: String) -> void:
	detections += 1
	log_event("detected", {"by": by, "zone": current_zone})
	print("[HIVE] ", by, " detected Pete in ", current_zone)
