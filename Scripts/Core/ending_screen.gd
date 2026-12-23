extends CanvasLayer

const ENDINGS := {
	"caught": [
		"[ radio static ]",
		"RADIO: Pete? Can you hear me? Will you make it to the extraction point?",
		"PETE: I'm on my way.",
		"HOLLOWED",
		],
	"left_behind": [
		"[ DETONATION ]",
		"RADIO: Pete? Pete, come in.",
		"RADIO: ...Pete?",
		"[ static ]",
		"LEFT BEHIND",
		],
	"extracted": [
		"RESCUE TEAM: We've got you, Pete. You're safe now.",
		"[ Pete's radio crackles ]",
		"RESCUE TEAM: Here, let me turn that off for you.",
		"EXTRACTED",
		],
	}

const OUTCOME_NAMES := {
	"caught": "HOLLOWED",
	"left_behind": "LEFT BEHIND",
	"extracted": "EXTRACTED",
	}

@export var seconds_per_line: float = 2.5

@onready var _dialogue: Label = $Dialogue
@onready var _prompt: Label = $Prompt

var _ending := ""
var _lines: Array = []
var _elapsed := 0.0
var _score := 0
var _skipped := false
var _stage := 0          # 0 = lines playing, 1 = lines done, 2 = report showing

func _ready() -> void:
	visible = false

func play(ending: String, elapsed_seconds: float, score: int) -> void:
	_ending = ending
	_elapsed = elapsed_seconds
	_score = score
	visible = true
	get_tree().paused = true
	_lines = ENDINGS[ending]
	_dialogue.text = ""
	_prompt.text = "SPACE to skip"
	for line in _lines:
		if _skipped:
			return
		_dialogue.text += line + "\n\n"
		await get_tree().create_timer(seconds_per_line).timeout
	_finish()

func _finish() -> void:
	_dialogue.text = "\n\n".join(PackedStringArray(_lines))
	_prompt.text = "SPACE: view Hive Scouting Report"
	_stage = 1

func _show_report() -> void:
	_dialogue.add_theme_font_size_override("font_size", 22)   # the report has more lines, so smaller text
	_dialogue.text = _build_report()
	_prompt.text = "SPACE to try again"
	_stage = 2

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("restart"):
		return
	match _stage:
		0:
			_skipped = true
			_finish()
		1:
			_show_report()
		2:
			get_tree().paused = false
			get_tree().reload_current_scene()

# ---------- THE REPORT: built only from what the Hive actually recorded ----------
func _build_report() -> String:
	var r: Array[String] = []
	r.append("HIVE SCOUTING REPORT")
	r.append("SUBJECT: PETE   |   OUTCOME: %s" % OUTCOME_NAMES[_ending])
	r.append("")
	r.append("ROUTE: " + "  >  ".join(PackedStringArray(Hive.zones_visited)))
	r.append("TIME IN FACILITY: %ds" % roundi(_elapsed))
	r.append("DETECTIONS: %d   |   HIVE TRANSMISSIONS: %d   |   NOISES: %d"
			% [Hive.detections, Hive.reports_sent, Hive.noises_made])
	r.append("PEAK HIVE AWARENESS: %d%%" % roundi(Hive.peak_awareness))
	r.append("")
	r.append(_first_sighting())
	r.append("")
	r.append("ASSESSMENT: " + _assessment())
	if _ending == "extracted":
		r.append("")
		r.append("SCORE: %d" % _score)
	return "\n".join(PackedStringArray(r))

func _first_sighting() -> String:
	for e in Hive.events:
		if e["type"] == "detected":
			return "First sighting: %s, %s, after %ss." % [e["by"], e["zone"], e["time"]]
	return "The Hive never saw the subject."

func _assessment() -> String:
	if Hive.detections == 0:
		return "STEALTH-ORIENTED SUBJECT"
	if Hive.detections >= 3:
		return "REPEATEDLY EXPOSED SUBJECT"
	if Hive.noises_made >= 10:
		return "HIGH-RISK MOVER"
	return "EVASIVE SUBJECT"