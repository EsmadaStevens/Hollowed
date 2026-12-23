extends Node

const FILE_PATH: String = "user://leaderboard.json"
const MAX_ENTRIES: int = 10

var _entries: Array[Dictionary] = []

func _ready() -> void:
	_load_entries()

func qualifies(score: int) -> bool:
	if score <= 0:
		return false
	if _entries.size() < MAX_ENTRIES:
		return true
	return score > int(_entries[_entries.size() - 1]["score"])

func add_entry(initials: String, score: int, time: int, detections: int) -> int:
	if not _is_valid_initials(initials) or not qualifies(score) or time < 0 or detections < 0:
		return 0

	var entry: Dictionary = {
		"initials": initials.to_upper(),
		"score": score,
		"time": time,
		"detections": detections,
	}
	var rank: int = _insert_sorted(entry)
	if _entries.size() > MAX_ENTRIES:
		_entries.resize(MAX_ENTRIES)
	_save_entries()
	return rank

func get_entries() -> Array:
	return _entries.duplicate(true)

func _load_entries() -> void:
	_entries.clear()
	if not FileAccess.file_exists(FILE_PATH):
		return

	var file: FileAccess = FileAccess.open(FILE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Array:
		push_warning("[GAME] Ignoring invalid leaderboard data: expected an array.")
		return

	for raw_entry: Variant in parsed:
		if not raw_entry is Dictionary:
			push_warning("[GAME] Ignoring invalid leaderboard entry: expected an object.")
			continue
		var parsed_entry: Dictionary = raw_entry
		if not _is_valid_entry(parsed_entry):
			continue
		var entry: Dictionary = parsed_entry.duplicate()
		entry["initials"] = String(entry["initials"]).to_upper()
		entry["score"] = int(entry["score"])
		entry["time"] = int(entry["time"])
		entry["detections"] = int(entry["detections"])
		_insert_sorted(entry)
		if _entries.size() > MAX_ENTRIES:
			_entries.resize(MAX_ENTRIES)

func _save_entries() -> void:
	var file: FileAccess = FileAccess.open(FILE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(_entries, "\t"))
	file.close()

func _insert_sorted(entry: Dictionary) -> int:
	var index: int = 0
	var score: int = int(entry["score"])
	# Advancing past equal scores keeps existing entries ahead of newer ones.
	while index < _entries.size() and int(_entries[index]["score"]) >= score:
		index += 1
	_entries.insert(index, entry)
	return index + 1

func _is_valid_entry(entry: Dictionary) -> bool:
	for field_name: String in ["initials", "score", "time", "detections"]:
		if not entry.has(field_name):
			push_warning("[GAME] Ignoring leaderboard entry: missing '%s' field." % field_name)
			return false
	if typeof(entry["initials"]) != TYPE_STRING:
		push_warning("[GAME] Ignoring leaderboard entry: 'initials' must be a string.")
		return false
	if not _is_valid_integer_value(entry["score"]):
		push_warning("[GAME] Ignoring leaderboard entry: 'score' must be a finite, convertible number.")
		return false
	if not _is_valid_integer_value(entry["time"]):
		push_warning("[GAME] Ignoring leaderboard entry: 'time' must be a finite, convertible number.")
		return false
	if not _is_valid_integer_value(entry["detections"]):
		push_warning("[GAME] Ignoring leaderboard entry: 'detections' must be a finite, convertible number.")
		return false
	if not _is_valid_initials(entry["initials"]):
		push_warning("[GAME] Ignoring leaderboard entry: 'initials' must contain 1–3 ASCII letters.")
		return false
	if float(entry["score"]) <= 0.0:
		push_warning("[GAME] Ignoring leaderboard entry: 'score' must be greater than zero.")
		return false
	if float(entry["time"]) < 0.0:
		push_warning("[GAME] Ignoring leaderboard entry: 'time' cannot be negative.")
		return false
	if float(entry["detections"]) < 0.0:
		push_warning("[GAME] Ignoring leaderboard entry: 'detections' cannot be negative.")
		return false
	return true

func _is_valid_integer_value(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number: float = value
	# Keep conversion inside the signed 64-bit range, where int() is defined.
	return is_finite(number) and number >= -9223372036854775808.0 and number <= 9223372036854774784.0

func _is_valid_initials(initials: String) -> bool:
	if initials.length() < 1 or initials.length() > 3:
		return false
	for index: int in range(initials.length()):
		var character_code: int = initials.unicode_at(index)
		if character_code < 65 or character_code > 90:
			if character_code < 97 or character_code > 122:
				return false
	return true