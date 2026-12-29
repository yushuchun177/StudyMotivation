class_name MissionData
extends Resource

@export var mission_id: String = ""
@export var title: String = ""
@export var module_name: String = ""
@export var target_value: int = 0
@export var reward_coins: int = 0
@export var reward_points: int = 0

static func from_dict(data: Dictionary) -> MissionData:
	var m: MissionData = MissionData.new()
	m.mission_id = str(data.get("mission_id", ""))
	m.title = str(data.get("title", ""))
	m.module_name = str(data.get("module_name", ""))
	m.target_value = int(data.get("target_value", 0))
	m.reward_coins = int(data.get("reward_coins", 0))
	m.reward_points = int(data.get("reward_points", 0))
	return m
