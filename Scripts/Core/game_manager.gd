extends Node3D

signal time_changed(seconds_left: float)
signal objective_changed(text: String)

@export var archive_scene: PackedScene
@export var archive_spawns: Array[Node3D] = []
@export var extraction: Area3D
@export var ending_screen: CanvasLayer          # NEW
@export var countdown_seconds: float = 120.0

var has_archive := false
var _seconds_left: float = 0.0
var _game_over := false                         # true once any ending has started

func _ready() -> void:
	Hive.reset()
	Radio.reset()
	Radio.play("opening")
	Sfx.start_alarm()
	add_to_group("game_manager")                # lets the infected find us (see infected.gd)
	_seconds_left = countdown_seconds
	time_changed.emit(_seconds_left)
	objective_changed.emit("Find the research archive")
	extraction.visible = false
	extraction.body_entered.connect(_on_extraction_entered)
	_spawn_archive()

func _process(delta: float) -> void:
	if _game_over:
		return
	var previous: float = _seconds_left
	_seconds_left = maxf(_seconds_left - delta, 0.0)
	# Vance checks in about 25 seconds into the run
	if countdown_seconds - _seconds_left > 25.0:
		Radio.play("vance_reactor")
	if _seconds_left != previous:
		time_changed.emit(_seconds_left)
	if _seconds_left <= 0.0:
		_end_run("left_behind")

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
	extraction.visible = true
	objective_changed.emit("Reach extraction at the Dock")
	print("[GAME] Pete has the archive. Get to extraction!")
	Radio.play("archive_found", true)
	Sfx.play(Sfx.ARCHIVE_PICKUP, -4.0)

func _on_extraction_entered(body: Node3D) -> void:
	if _game_over or not body.is_in_group("player"):
		return
	if has_archive:
		_end_run("extracted")
	else:
		print("[GAME] Extraction locked: find the archive first")

# Called by an infected when it catches Pete
func on_pete_caught(caught_by: String) -> void:
	print("[GAME] Pete was caught by ", caught_by)
	_end_run("caught")

# Every ending goes through here, so only ONE ending can ever happen per run
func _end_run(ending: String) -> void:
	if _game_over:
		return
	_game_over = true
	print("[GAME] Run ended: ", ending)
	var elapsed := countdown_seconds - _seconds_left
	var score := 0
	if ending == "extracted":
		# Design doc formula: 1000 + 20 per second left - 150 per detection
		score = maxi(1000 + roundi(20.0 * _seconds_left) - 150 * Hive.detections, 0)
	ending_screen.play(ending, elapsed, score)
