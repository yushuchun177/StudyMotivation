class_name GachaPoolData
extends Resource

@export var pool_id: String = ""
@export var pool_name: String = ""
@export var pool_type: String = "dressup"
@export var cost_single: int = 100
@export var cost_ten: int = 900
@export var reward_type: String = "costume"
@export var is_limited: bool = false
@export var start_time: int = 0
@export var end_time: int = 0
@export var costume_ids: Array[String] = []
@export var rates: Dictionary = {}
@export var pity_threshold: int = 10

func get_pool_name() -> String:
	return pool_name

func get_costume_ids() -> Array[String]:
	return costume_ids.duplicate()

func is_available() -> bool:
	var now: int = int(Time.get_unix_time_from_system())
	if start_time > 0 and now < start_time:
		return false
	if end_time > 0 and now > end_time:
		return false
	return true

func draw_costume() -> String:
	return ""

static func from_dict(data: Dictionary) -> GachaPoolData:
	var p: GachaPoolData = GachaPoolData.new()
	p.pool_id = str(data.get("pool_id", ""))
	p.pool_name = str(data.get("pool_name", ""))
	p.pool_type = str(data.get("pool_type", "dressup"))
	p.cost_single = int(data.get("cost_single", 100))
	p.cost_ten = int(data.get("cost_ten", 900))
	p.reward_type = str(data.get("reward_type", "costume"))
	p.is_limited = bool(data.get("is_limited", false))
	p.start_time = int(data.get("start_time", 0))
	p.end_time = int(data.get("end_time", 0))
	p.pity_threshold = maxi(1, int(data.get("pity_threshold", 10)))
	var ids: Array[String] = []
	for item in data.get("costume_ids", []):
		ids.append(str(item))
	p.costume_ids = ids
	p.rates = (data.get("rates", {}) as Dictionary).duplicate(true)
	return p
