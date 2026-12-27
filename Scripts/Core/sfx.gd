extends Node

# Every sound in the game lives here. Other systems don't know about sound:
# this script listens to their signals and reacts.

const AMBIENCE: AudioStreamOggVorbis = preload("res://Assets/Audio/ambience.ogg")
const ALARM: AudioStreamOggVorbis = preload("res://Assets/Audio/alarm.ogg")
const RADIO_OPEN: AudioStream = preload("res://Assets/Audio/radio_open.wav")
const DEBRIS_CRASH: AudioStream = preload("res://Assets/Audio/debris_crash.wav")
const HIVE_PULSE: AudioStream = preload("res://Assets/Audio/hive_pulse.wav")
const ARCHIVE_PICKUP: AudioStream = preload("res://Assets/Audio/archive_pickup.wav")
const FOOTSTEPS: Array[AudioStream] = [
	preload("res://Assets/Audio/footstep_1.wav"),
	preload("res://Assets/Audio/footstep_2.wav"),
	preload("res://Assets/Audio/footstep_3.wav"),
]

# Volumes in decibels: 0 = full, -6 = about half, lower = quieter
@export var ambience_db: float = -8.0
@export var alarm_db: float = -16.0

func _ready() -> void:
	_play_loop(AMBIENCE, ambience_db)
	_play_loop(ALARM, alarm_db)
	Radio.line_started.connect(_on_radio_line_started)
	Hive.noise_reported.connect(_on_noise_reported)
	Hive.sighting_reported.connect(_on_sighting_reported)

# Background sounds that never stop
func _play_loop(stream: AudioStreamOggVorbis, volume_db: float) -> void:
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	player.play()

# Play a sound once, then clean up after itself.
# pitch_variation makes repeated sounds slightly different each time.
func play(stream: AudioStream, volume_db: float = 0.0, pitch_variation: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _on_radio_line_started(_speaker: String, _text: String) -> void:
	play(RADIO_OPEN, -8.0, 0.05)

# Loud noises are debris, quiet ones are sprinting footsteps
func _on_noise_reported(_position: Vector3, loudness: float) -> void:
	if loudness >= 8.0:
		play(DEBRIS_CRASH, -2.0, 0.05)
	else:
		play(FOOTSTEPS.pick_random(), -6.0, 0.1)

func _on_sighting_reported(_position: Vector3, _reporter: Node) -> void:
	play(HIVE_PULSE, -4.0, 0.05)
