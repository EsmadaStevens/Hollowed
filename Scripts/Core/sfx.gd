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
@export var alarm_interval: float = 30.0     # seconds from one alarm to the next

var _alarm_player: AudioStreamPlayer
var _alarm_timer: Timer

func _ready() -> void:
	_play_loop(AMBIENCE, ambience_db)
	_setup_alarm()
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

# The alarm rings once, then stays silent until the timer runs out again
func _setup_alarm() -> void:
	_alarm_player = AudioStreamPlayer.new()
	_alarm_player.stream = ALARM
	_alarm_player.volume_db = alarm_db
	add_child(_alarm_player)
	_alarm_timer = Timer.new()
	add_child(_alarm_timer)
	_alarm_timer.timeout.connect(_alarm_player.play)

# Called at the start of every run, so the alarm always lines up with the countdown
func start_alarm() -> void:
	_alarm_player.play()
	_alarm_timer.start(alarm_interval)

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