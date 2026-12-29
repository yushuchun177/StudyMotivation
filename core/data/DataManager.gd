extends Node

signal data_changed()
signal config_error(path: String)

var player_data: PlayerData = PlayerData.new()
var costumes: Dictionary = {}
var gacha_pools: Dictionary = {}
var questions: Array[QuestionData] = []
var match3_levels: Array[Dictionary] = []
var td_levels: Array[Dictionary] = []
var missing_files: Array[String] = []

const CONFIG_FILES: Dictionary = {
	"costumes": "res://data/costumes/costumes.json",
	"gacha_pools": "res://data/costumes/gacha_pools.json",
	"questions": "res://data/study/questions.json",
	"match3_levels": "res://data/match3/match3_levels.json",
	"td_levels": "res://data/towerdefense/td_levels.json"
}

const POINT_FIELDS: Dictionary = {
	"study": "study_points",
	"gacha": "gacha_points",
	"match3": "match3_points",
	"td": "td_points",
	"coins": "coins"
}

func setup(data: PlayerData) -> void:
	player_data = data if data != null else PlayerData.new()
	load_configs()
	data_changed.emit()

func load_configs() -> void:
	costumes.clear()
	gacha_pools.clear()
	questions.clear()
	match3_levels.clear()
	td_levels.clear()
	missing_files.clear()

	var costume_doc: Dictionary = _load_json(str(CONFIG_FILES["costumes"]))
	for item in costume_doc.get("costumes", []):
		if item is Dictionary:
			var c: CostumeData = CostumeData.from_dict(item)
			if not c.costume_id.is_empty():
				costumes[c.costume_id] = c

	var pool_doc: Dictionary = _load_json(str(CONFIG_FILES["gacha_pools"]))
	for item in pool_doc.get("pools", []):
		if item is Dictionary:
			var p: GachaPoolData = GachaPoolData.from_dict(item)
			if not p.pool_id.is_empty():
				gacha_pools[p.pool_id] = p

	var q_doc: Dictionary = _load_json(str(CONFIG_FILES["questions"]))
	for item in q_doc.get("questions", []):
		if item is Dictionary:
			questions.append(QuestionData.from_dict(item))

	var m3_doc: Dictionary = _load_json(str(CONFIG_FILES["match3_levels"]))
	for item in m3_doc.get("levels", []):
		if item is Dictionary:
			match3_levels.append(item)

	var td_doc: Dictionary = _load_json(str(CONFIG_FILES["td_levels"]))
	for item in td_doc.get("levels", []):
		if item is Dictionary:
			td_levels.append(item)

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		missing_files.append(path)
		config_error.emit(path)
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		missing_files.append(path)
		config_error.emit(path)
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		config_error.emit(path)
		return {}
	return parsed

func get_player_data() -> PlayerData:
	return player_data

func set_player_data(data: PlayerData) -> void:
	if data == null:
		return
	player_data = data
	data_changed.emit()

func get_costumes() -> Dictionary:
	return costumes

func get_costume(id: String) -> CostumeData:
	return costumes.get(id, null) as CostumeData

func get_gacha_pools() -> Dictionary:
	return gacha_pools

func get_questions() -> Array[QuestionData]:
	return questions

func get_match3_levels() -> Array[Dictionary]:
	return match3_levels

func get_td_levels() -> Array[Dictionary]:
	return td_levels

func get_points(category: String) -> int:
	var field: String = str(POINT_FIELDS.get(category, ""))
	if field.is_empty():
		return 0
	return int(player_data.get(field))

func add_points(category: String, amount: int) -> bool:
	if amount <= 0 or not POINT_FIELDS.has(category):
		return false
	var ok: bool = false
	match category:
		"study": ok = player_data.add_study_points(amount)
		"gacha": ok = player_data.add_gacha_points(amount)
		"match3": ok = player_data.add_match3_points(amount)
		"td": ok = player_data.add_td_points(amount)
		"coins": ok = player_data.add_coins(amount)
	if not ok:
		return false
	notify_changed()
	return true

func spend_points(category: String, amount: int) -> bool:
	if amount <= 0 or not POINT_FIELDS.has(category):
		return false
	var ok: bool = false
	match category:
		"gacha": ok = player_data.spend_gacha_points(amount)
		"coins": ok = player_data.spend_coins(amount)
		_: return false
	if ok:
		notify_changed()
	return ok

func unlock_costume(costume_id: String) -> bool:
	if not costumes.has(costume_id):
		return false
	var ok: bool = player_data.unlock_costume(costume_id)
	if ok:
		notify_changed()
	return ok

func is_costume_unlocked(costume_id: String) -> bool:
	return player_data.is_costume_unlocked(costume_id)

func equip_costume(costume_id: String, category: String) -> bool:
	if not costumes.has(costume_id):
		return false
	var c: CostumeData = costumes[costume_id] as CostumeData
	if c == null or c.category != category:
		return false
	var ok: bool = player_data.equip_costume(costume_id, category)
	if ok:
		notify_changed()
	return ok

func unequip_costume(category: String) -> void:
	player_data.unequip_costume(category)
	notify_changed()

func get_equipped() -> Dictionary:
	return player_data.get_equipped()

func record_gacha(entry: Dictionary) -> void:
	player_data.record_gacha(entry)
	notify_changed()

func get_pity(pool_id: String) -> int:
	return player_data.get_pity(pool_id)

func set_pity(pool_id: String, value: int) -> void:
	player_data.set_pity(pool_id, value)
	notify_changed()

func unlock_module(module_name: String) -> bool:
	var ok: bool = player_data.unlock_module(module_name)
	if ok:
		notify_changed()
	return ok

func is_module_unlocked(module_name: String) -> bool:
	return player_data.is_module_unlocked(module_name)

func get_setting(key: String, fallback: Variant = null) -> Variant:
	return player_data.get_setting(key, fallback)

func set_setting(key: String, value: Variant) -> void:
	player_data.set_setting(key, value)
	notify_changed()

func mark_dirty() -> void:
	player_data.has_unsynced_changes = true

func clear_dirty() -> void:
	player_data.has_unsynced_changes = false

func notify_changed() -> void:
	player_data.last_save_time = int(Time.get_unix_time_from_system())
	mark_dirty()
	data_changed.emit()
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null:
		gm.notify_data_changed()
