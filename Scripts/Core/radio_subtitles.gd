extends CanvasLayer

# Each speaker has their own colour so players learn who's talking
const SPEAKER_COLOURS := {
	"COMMAND": Color(0.6, 0.85, 1.0),
	"PETE": Color(1, 1, 1),
	"VANCE": Color(1.0, 0.8, 0.4),
	}

@onready var _label: Label = $Subtitle
@onready var _backing: ColorRect = $SubtitleBacking

func _ready() -> void:
	_label.text = ""
	_set_subtitle_visible(false)
	Radio.line_started.connect(_on_line_started)
	Radio.line_finished.connect(_on_line_finished)

func _on_line_started(speaker: String, text: String) -> void:
	_label.text = "%s: %s" % [speaker, text]
	_label.modulate = SPEAKER_COLOURS.get(speaker, Color(1, 1, 1))
	_set_subtitle_visible(true)

func _on_line_finished() -> void:
	_label.text = ""
	_set_subtitle_visible(false)

func _set_subtitle_visible(is_visible: bool) -> void:
	_label.visible = is_visible
	_backing.visible = is_visible
