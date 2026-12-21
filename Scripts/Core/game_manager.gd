extends Node3D

signal time_changed(seconds_left: float)
signal objective_changed(text: String)

@export var archive_scene: PackedScene
@export var archive_spawns: Array[Node3D] = []
@export var extraction: Area3D                   # NEW
@export var countdown_seconds: float = 120.0

var has_archive := false
var _seconds_left: float = 0.0
var _has_escaped: bool = false
var _detonation_started: bool = false

func _ready() -> void:
	_seconds_left = countdown_seconds
	time_changed.emit(_seconds_left)
	objective_changed.emit("Find the research archive")
	# NEW: extraction stays hidden until Pete has the archive
	extraction.visible = false
	extraction.body_entered.connect(_on_extraction_entered)
	_spawn_archive()

func _process(delta: float) -> void:
	if _has_escaped or _detonation_started:
		return

	var previous_seconds_left: float = _seconds_left
	_seconds_left = maxf(_seconds_left - delta, 0.0)
	if _seconds_left != previous_seconds_left:
		time_changed.emit(_seconds_left)

	if _seconds_left <= 0.0:
		_detonation_started = true
		print("[GAME] DETONATION: Pete was left behind")
		get_tree().reload_current_scene.call_deferred()

func _spawn_archive() -> void:
	if archive_scene == null or archive_spawns.is_empty():
		push_warning("GameManager: archive scene or spawn points not set")
		return
	var spot: Node3D = archive_spawns.pick_random()
	var archive := archive_scene.instantiate()
	add_child(archive)
	archive.global_position = spot.global_position
	archive.collected.connect(_on_archive_collected)
	print("[GAME] Archive placed in ", spot.name)

func _on_archive_collected() -> void:
	has_archive = true
	extraction.visible = true                    # NEW: light up the exit
	objective_changed.emit("Reach extraction at the Dock")
	print("[GAME] Pete has the archive. Get to extraction!")

# NEW: what happens when someone steps on the pad
func _on_extraction_entered(body: Node3D) -> void:
	if _has_escaped or _detonation_started or not body.is_in_group("player"):
		return
	if has_archive:
		_has_escaped = true
		print("[GAME] ESCAPED with the archive!")
		get_tree().reload_current_scene.call_deferred()   # TEMPORARY: becomes the Extraction ending
	else:
		print("[GAME] Extraction locked: find the archive first")
