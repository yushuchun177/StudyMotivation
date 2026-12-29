class_name PlayerData
extends Resource

@export var player_id: String = ""
@export var nickname: String = "学习小助手"
@export var coins: int = 0
@export var study_points: int = 0
@export var gacha_points: int = 1000
@export var match3_points: int = 0
@export var td_points: int = 0
@export var unlocked_costumes: Array[String] = []
@export var equipped: Dictionary = {}
@export var gacha_records: Array[Dictionary] = []
@export var wrong_answers: Array[Dictionary] = []
@export var pity_progress: Dictionary = {}
@export var unlocked_modules: Array[String] = ["study", "dressup", "gacha", "match3", "towerdefense"]
@export var settings: Dictionary = {"sync_enabled": false}
@export var has_unsynced_changes: bool = true
@export var last_save_time: int = 0
@export var create_time: int = 0

func add_coins(amount: int) -> bool:
	if amount <= 0:
		return false
	coins += amount
	return true

func spend_coins(amount: int) -> bool:
	if amount <= 0 or coins < amount:
		return false
	coins -= amount
	return true

func add_study_points(amount: int) -> bool:
	if amount <= 0:
		return false
	study_points += amount
	return true

func add_gacha_points(amount: int) -> bool:
	if amount <= 0:
		return false
	gacha_points += amount
	return true

func spend_gacha_points(amount: int) -> bool:
	if amount <= 0 or gacha_points < amount:
		return false
	gacha_points -= amount
	return true

func add_match3_points(amount: int) -> bool:
	if amount <= 0:
		return false
	match3_points += amount
	return true

func add_td_points(amount: int) -> bool:
	if amount <= 0:
		return false
	td_points += amount
	return true

func unlock_costume(costume_id: String) -> bool:
	if costume_id.is_empty() or is_costume_unlocked(costume_id):
		return false
	unlocked_costumes.append(costume_id)
	return true

func is_costume_unlocked(costume_id: String) -> bool:
	return unlocked_costumes.has(costume_id)

func equip_costume(costume_id: String, category: String) -> bool:
	if costume_id.is_empty() or category.is_empty() or not is_costume_unlocked(costume_id):
		return false
	equipped[category] = costume_id
	return true

func unequip_costume(category: String) -> void:
	equipped.erase(category)

func get_equipped() -> Dictionary:
	return equipped.duplicate(true)

func record_wrong(question_id: String, selected_index: int) -> void:
	for entry in wrong_answers:
		if str(entry.get("question_id", "")) == question_id:
			entry["selected_index"] = selected_index
			entry["time"] = int(Time.get_unix_time_from_system())
			return
	wrong_answers.append({
		"question_id": question_id,
		"selected_index": selected_index,
		"time": int(Time.get_unix_time_from_system())
	})

func clear_wrong(question_id: String) -> void:
	for i in range(wrong_answers.size() - 1, -1, -1):
		if str(wrong_answers[i].get("question_id", "")) == question_id:
			wrong_answers.remove_at(i)

func get_wrong_answers() -> Array[Dictionary]:
	return wrong_answers.duplicate(true)

func record_gacha(entry: Dictionary) -> void:
	gacha_records.append(entry.duplicate(true))
	if gacha_records.size() > 100:
		gacha_records = gacha_records.slice(gacha_records.size() - 100)

func get_pity(pool_id: String) -> int:
	return int(pity_progress.get(pool_id, 0))

func set_pity(pool_id: String, value: int) -> void:
	pity_progress[pool_id] = maxi(0, value)

func unlock_module(module_name: String) -> bool:
	if module_name.is_empty() or is_module_unlocked(module_name):
		return false
	unlocked_modules.append(module_name)
	return true

func is_module_unlocked(module_name: String) -> bool:
	return unlocked_modules.has(module_name)

func get_setting(key: String, fallback: Variant = null) -> Variant:
	return settings.get(key, fallback)

func set_setting(key: String, value: Variant) -> void:
	settings[key] = value

func snapshot() -> Dictionary:
	return to_dict()

func restore(data: Dictionary) -> void:
	from_dict(data)

func to_dict() -> Dictionary:
	return {
		"player_id": player_id,
		"nickname": nickname,
		"coins": coins,
		"study_points": study_points,
		"gacha_points": gacha_points,
		"match3_points": match3_points,
		"td_points": td_points,
		"unlocked_costumes": unlocked_costumes.duplicate(),
		"equipped": equipped.duplicate(true),
		"gacha_records": gacha_records.duplicate(true),
		"wrong_answers": wrong_answers.duplicate(true),
		"pity_progress": pity_progress.duplicate(true),
		"unlocked_modules": unlocked_modules.duplicate(),
		"settings": settings.duplicate(true),
		"has_unsynced_changes": has_unsynced_changes,
		"last_save_time": last_save_time,
		"create_time": create_time
	}

func from_dict(data: Dictionary) -> bool:
	if not (data is Dictionary):
		return false
	player_id = _as_str(data.get("player_id", player_id))
	nickname = _as_str(data.get("nickname", nickname))
	coins = _as_int(data.get("coins", coins))
	study_points = _as_int(data.get("study_points", study_points))
	gacha_points = _as_int(data.get("gacha_points", gacha_points))
	match3_points = _as_int(data.get("match3_points", match3_points))
	td_points = _as_int(data.get("td_points", td_points))
	unlocked_costumes = _as_str_array(data.get("unlocked_costumes", unlocked_costumes))
	equipped = _as_dict(data.get("equipped", equipped))
	gacha_records = _as_dict_array(data.get("gacha_records", gacha_records))
	wrong_answers = _as_dict_array(data.get("wrong_answers", wrong_answers))
	pity_progress = _as_dict(data.get("pity_progress", pity_progress))
	unlocked_modules = _as_str_array(data.get("unlocked_modules", unlocked_modules))
	settings = _as_dict(data.get("settings", settings))
	has_unsynced_changes = bool(data.get("has_unsynced_changes", true))
	last_save_time = _as_int(data.get("last_save_time", last_save_time))
	create_time = _as_int(data.get("create_time", create_time))
	return true

func _as_str(v: Variant) -> String:
	return str(v) if v is String or v is StringName else ""

func _as_int(v: Variant) -> int:
	return int(v) if v is int or v is float else 0

func _as_dict(v: Variant) -> Dictionary:
	return v.duplicate(true) if v is Dictionary else {}

func _as_str_array(v: Variant) -> Array[String]:
	var out: Array[String] = []
	if v is Array:
		for item in v:
			if item is String or item is StringName:
				out.append(str(item))
	return out

func _as_dict_array(v: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if v is Array:
		for item in v:
			if item is Dictionary:
				out.append(item.duplicate(true))
	return out
