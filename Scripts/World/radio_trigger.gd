extends Area3D

@export var sequence_id: String = ""      # which radio sequence to play
@export var interrupt: bool = true

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and sequence_id != "":
		Radio.play(sequence_id, interrupt)           # the Radio makes sure it only plays once
		# the Radio makes sure it only plays once
