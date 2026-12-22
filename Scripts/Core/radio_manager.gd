extends Node

signal line_started(speaker: String, text: String)
signal line_finished

const LINES := {
	"opening": [
		["COMMAND", "Detonation is authorised. Is anyone still inside?"],
		["PETE", "This is Pete. I'm in the Research Lab."],
		["COMMAND", "We need that research archive, Pete. Get it to the Dock."],
		],
	"vance_reactor": [
		["VANCE", "Pete? It's Vance. I'm cutting through the Reactor."],
		],
	"vance_jammed": [
		["VANCE", "Reactor door's jammed. I'll find another way round."],
		],
	"archive_found": [
		["PETE", "Command, I've got the archive."],
		["COMMAND", "Good work. Get to the Dock, now."],
		["VANCE", "I'm nearly at the Dock. Don't wait for me, Pete."],
		],
	}

var transmissions := 0

var _queue: Array = []
var _played := {}
var _run := 0          # changes every run
var _line_token := 0   # changes whenever a line is interrupted

func reset() -> void:
	_run += 1
	_queue.clear()
	_played.clear()
	transmissions = 0
	line_finished.emit()

# interrupt = true: drop whatever is playing and say this NOW.
# Use it for lines that react to something the player just did.
func play(sequence_id: String, interrupt: bool = false) -> void:
	if _played.has(sequence_id):
		return
	_played[sequence_id] = true
	var was_idle := _queue.is_empty()
	if interrupt:
		_queue.clear()
	_queue.append_array(LINES[sequence_id])
	if was_idle or interrupt:
		_line_token += 1               # any line still waiting on its timer is now cancelled
		_play_next(_run, _line_token)

func _play_next(run: int, token: int) -> void:
	if run != _run or token != _line_token:
		return                         # this line was interrupted or is from an old run
	if _queue.is_empty():
		line_finished.emit()
		return
	var line: Array = _queue[0]
	var speaker: String = line[0]
	var text: String = line[1]
	transmissions += 1
	line_started.emit(speaker, text)
	await get_tree().create_timer(1.2 + text.length() * 0.04, false).timeout
	if run != _run or token != _line_token:
		return
	_queue.pop_front()
	_play_next(run, token)
