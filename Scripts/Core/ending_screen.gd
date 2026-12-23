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
@onready var _initials_panel: VBoxContainer = $InitialsPanel
@onready var _initials_input: LineEdit = $InitialsPanel/InitialsInput
@onready var _leaderboard_panel: VBoxContainer = $LeaderboardPanel
@onready var _leaderboard_grid: GridContainer = $LeaderboardPanel/LeaderboardGrid
@onready var _empty_leaderboard: Label = $LeaderboardPanel/EmptyMessage

var _ending := ""
var _lines: Array = []
var _elapsed := 0.0
var _score := 0
var _skipped := false
var _stage := 0          # 0 = lines, 1 = lines done, 2 = report, 3 = initials, 4 = leaderboard
var _updating_initials: bool = false

func _ready() -> void:
	visible = false
	_initials_input.text_changed.connect(_on_initials_text_changed)
	_initials_input.text_submitted.connect(_on_initials_submitted)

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

func _show_initials() -> void:
	_dialogue.hide()
	_leaderboard_panel.hide()
	_initials_panel.show()
	_initials_input.clear()
	_prompt.text = "ENTER to submit"
	_stage = 3
	_initials_input.grab_focus()

func _show_leaderboard(new_entry_rank: int) -> void:
	_initials_input.release_focus()
	_dialogue.hide()
	_initials_panel.hide()
	_leaderboard_panel.show()
	_prompt.text = "SPACE to try again"
	_stage = 4
	_populate_leaderboard(new_entry_rank)

func _populate_leaderboard(new_entry_rank: int) -> void:
	for child: Node in _leaderboard_grid.get_children():
		child.queue_free()

	var entries: Array = Leaderboard.get_entries()
	_empty_leaderboard.visible = entries.is_empty()
	if entries.is_empty():
		return

	var headings: Array[String] = ["RANK", "INITIALS", "SCORE", "TIME", "DETECTIONS"]
	for heading: String in headings:
		_add_leaderboard_cell(heading, 22, Color.WHITE)

	for index: int in range(entries.size()):
		var entry: Dictionary = entries[index]
		var rank: int = index + 1
		var row_color: Color = Color(1.0, 0.8, 0.4) if rank == new_entry_rank else Color.WHITE
		_add_leaderboard_cell("%02d" % rank, 26, row_color)
		_add_leaderboard_cell(String(entry["initials"]), 26, row_color)
		_add_leaderboard_cell(str(entry["score"]), 26, row_color)
		_add_leaderboard_cell("%ds" % int(entry["time"]), 26, row_color)
		_add_leaderboard_cell(str(entry["detections"]), 26, row_color)

func _add_leaderboard_cell(text: String, font_size: int, color: Color) -> void:
	var cell: Label = Label.new()
	cell.text = text
	cell.custom_minimum_size = Vector2(150, 0)
	cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_theme_font_size_override("font_size", font_size)
	cell.add_theme_color_override("font_color", color)
	_leaderboard_grid.add_child(cell)

func _unhandled_input(event: InputEvent) -> void:
	if not visible or _stage == 3 or not event.is_action_pressed("restart"):
		return
	match _stage:
		0:
			_skipped = true
			_finish()
		1:
			_show_report()
		2:
			if _ending == "extracted":
				if Leaderboard.qualifies(_score):
					_show_initials()
				else:
					_show_leaderboard(0)
			else:
				_restart_run()
		4:
			_restart_run()

func _restart_run() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_initials_text_changed(new_text: String) -> void:
	if _updating_initials:
		return
	var sanitized: String = ""
	for index: int in range(new_text.length()):
		var character_code: int = new_text.unicode_at(index)
		if character_code >= 97 and character_code <= 122:
			character_code -= 32
		if character_code >= 65 and character_code <= 90 and sanitized.length() < 3:
			sanitized += String.chr(character_code)
	if sanitized != new_text:
		_updating_initials = true
		_initials_input.text = sanitized
		_initials_input.caret_column = sanitized.length()
		_updating_initials = false

func _on_initials_submitted(_submitted_text: String) -> void:
	var initials: String = _initials_input.text
	if initials.is_empty():
		return
	var rank: int = Leaderboard.add_entry(initials, _score, roundi(_elapsed), Hive.detections)
	if rank > 0:
		_show_leaderboard(rank)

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