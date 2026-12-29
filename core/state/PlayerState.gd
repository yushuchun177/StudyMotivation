class_name PlayerState
extends RefCounted

var data: PlayerData = null

func bind(player_data: PlayerData) -> void:
	data = player_data

func get_data() -> PlayerData:
	return data

func clear() -> void:
	data = null
