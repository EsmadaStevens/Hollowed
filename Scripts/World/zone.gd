extends Area3D

@export var zone_name: String = ""                  # e.g. "Research Lab"
@export var size: Vector3 = Vector3(10, 2, 12)      # how big the room is

func _ready() -> void:
	# Each zone builds its OWN box, so changing one never changes the others
	var box := BoxShape3D.new()
	box.size = size
	$CollisionShape3D.shape = box
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		Hive.record_zone(zone_name)
