class_name GameState
extends RefCounted

enum Phase { BOOT, LOADING, LOBBY, MODULE }

var phase: Phase = Phase.BOOT
var current_module: String = ""

func set_phase(new_phase: Phase) -> void:
	phase = new_phase

func set_module(module_name: String) -> void:
	current_module = module_name
	phase = Phase.MODULE if module_name != "" else Phase.LOBBY

func reset() -> void:
	phase = Phase.BOOT
	current_module = ""
