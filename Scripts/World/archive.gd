extends Area3D

# Announces "I've been picked up" to whoever is listening
signal collected

func _ready() -> void:
	# Area3D tells us whenever a body walks into it
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	# Slowly spin so it catches the eye
	$MeshInstance3D.rotate_y(delta * 1.5)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):          # only Pete can take it, not the infected
		print("[GAME] Archive collected")
		collected.emit()
		queue_free()                         # remove it from the world
