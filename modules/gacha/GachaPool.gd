class_name GachaPool
extends RefCounted

const ORDER: Array[String] = ["N", "R", "SR", "SSR"]

var data: GachaPoolData

func _init(pool_data: GachaPoolData = null) -> void:
	data = pool_data

func get_pool_name() -> String:
	return data.get_pool_name() if data != null else ""

func is_available() -> bool:
	return data.is_available() if data != null else false

func draw_costume() -> String:
	return data.draw_costume() if data != null else ""

static func roll_rarity(rates: Dictionary, force_high: bool = false) -> String:
	var pool_rates: Dictionary = rates.duplicate(true)
	if force_high:
		pool_rates["N"] = 0.0
		pool_rates["R"] = 0.0
	var total: float = 0.0
	for key in ORDER:
		total += maxf(0.0, float(pool_rates.get(key, 0.0)))
	if total <= 0.0:
		return "N"
	var roll: float = randf() * total
	for key in ORDER:
		roll -= maxf(0.0, float(pool_rates.get(key, 0.0)))
		if roll <= 0.0:
			return key
	return "N"

static func pick_costume(rarity: String, by_rarity: Dictionary, fallback_ids: Array[String]) -> String:
	var candidates: Array = by_rarity.get(rarity, [])
	if candidates.is_empty():
		candidates = fallback_ids
	if candidates.is_empty():
		return ""
	return str(candidates[randi() % candidates.size()])
