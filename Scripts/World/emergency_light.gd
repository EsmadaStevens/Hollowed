extends OmniLight3D

@export var base_energy: float = 0.8
@export var pulse_speed: float = 1.5      # how fast it breathes
@export var pulse_amount: float = 0.6     # 0 = steady, 1 = fades fully out

var _t := 0.0

func _ready() -> void:
	_t = randf() * TAU    # start each light at a different point, so they don't all pulse together

func _process(delta: float) -> void:
	_t += delta * pulse_speed
	# sin() swings smoothly between -1 and 1; turn that into a slow fade in and out
	light_energy = base_energy * (1.0 - pulse_amount * 0.5 * (1.0 + sin(_t)))
