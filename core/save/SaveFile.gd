class_name SaveFile
extends Resource

@export var version: int = 2
@export var saved_at: int = 0
@export var player: Dictionary = {}
@export var dirty: bool = false

func to_dict() -> Dictionary:
	return {
		"version": version,
		"saved_at": saved_at,
		"dirty": dirty,
		"player": player.duplicate(true)
	}

func from_dict(data: Dictionary) -> bool:
	if not (data is Dictionary):
		return false
	version = int(data.get("version", 0))
	saved_at = int(data.get("saved_at", 0))
	dirty = bool(data.get("dirty", false))
	player = (data.get("player", {}) as Dictionary).duplicate(true)
	return true
