extends Node

# A "signal" is a broadcast: anyone listening hears it at the same moment
signal sighting_reported(position: Vector3, reporter: Node)

var last_known_position := Vector3.ZERO
var reports_sent := 0                     # we'll use this for the Scouting Report later

func report_sighting(position: Vector3, reporter: Node) -> void:
	last_known_position = position
	reports_sent += 1
	print("[HIVE] ", reporter.name, " reported Pete at ", position.round())
	sighting_reported.emit(position, reporter)
