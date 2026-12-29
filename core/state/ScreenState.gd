class_name ScreenState
extends RefCounted

signal screen_changed(new_screen: String)

const SCREENS: Array[String] = [
	"loading", "lobby", "study", "dressup", "gacha", "match3", "towerdefense"
]

var current: String = "loading"

func set_screen(screen_name: String) -> void:
	if not SCREENS.has(screen_name):
		return
	current = screen_name
	screen_changed.emit(current)

func get_screen() -> String:
	return current

func is_screen(screen_name: String) -> bool:
	return current == screen_name
