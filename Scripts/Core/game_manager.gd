extends Node3D

@export var archive_scene: PackedScene          # the archive "blueprint"
@export var archive_spawns: Array[Node3D] = []  # possible spots

var has_archive := false

func _ready() -> void:
	_spawn_archive()

func _spawn_archive() -> void:
	if archive_scene == null or archive_spawns.is_empty():
		push_warning("GameManager: archive scene or spawn points not set")
		return
	var spot: Node3D = archive_spawns.pick_random()   # a different spot each run
	var archive := archive_scene.instantiate()         # build a copy from the blueprint
	add_child(archive)
	archive.global_position = spot.global_position
	archive.collected.connect(_on_archive_collected)
	print("[GAME] Archive placed in ", spot.name)

func _on_archive_collected() -> void:
	has_archive = true
	print("[GAME] Pete has the archive. Get to extraction!")
