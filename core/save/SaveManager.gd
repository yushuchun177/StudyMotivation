extends Node

signal save_state_changed(state: String)

const SAVE_PATH: String = "user://study_motivation_save.json"
const TEMP_PATH: String = "user://study_motivation_save.tmp"
const DEFAULT_PATH: String = "res://data/player/player_default.json"
const SAVE_VERSION: int = 2

var current_data: PlayerData = PlayerData.new()
var last_error: String = ""
var save_count: int = 0

func _ready() -> void:
	load_save()

func load_save() -> PlayerData:
	last_error = ""
	var doc: Dictionary = {}
	if has_save():
		var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f == null:
			last_error = "无法打开本地存档"
			save_state_changed.emit("error")
			return _load_default()
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if not (parsed is Dictionary):
			last_error = "存档 JSON 解析失败，已回退默认数据"
			save_state_changed.emit("error")
			return _load_default()
		doc = parsed
		var version: int = int(doc.get("version", 0))
		if version < SAVE_VERSION:
			doc = migrate(doc)
		if not validate_save(doc):
			last_error = "存档字段缺失或类型错误，已回退默认数据"
			save_state_changed.emit("error")
			return _load_default()
		var sf: SaveFile = SaveFile.new()
		sf.from_dict(doc)
		current_data = PlayerData.new()
		current_data.from_dict(sf.player)
		save_state_changed.emit("loaded")
		return current_data
	save_state_changed.emit("default")
	return _load_default()

func save_save() -> bool:
	var sf: SaveFile = SaveFile.new()
	sf.version = SAVE_VERSION
	sf.saved_at = int(Time.get_unix_time_from_system())
	sf.dirty = current_data.has_unsynced_changes
	sf.player = current_data.to_dict()
	var f: FileAccess = FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if f == null:
		last_error = "无法写入临时存档"
		save_state_changed.emit("error")
		return false
	f.store_string(JSON.stringify(sf.to_dict(), "\t"))
	f.close()
	var err: Error = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(TEMP_PATH),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if err != OK:
		last_error = "存档替换失败：%d" % err
		save_state_changed.emit("error")
		return false
	save_count += 1
	save_state_changed.emit("saved")
	return true

func reset_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	if FileAccess.file_exists(TEMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
	current_data = _load_default()
	save_save()

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func validate_save(data: Dictionary) -> bool:
	if not (data is Dictionary):
		return false
	if not (data.has("version") and data.has("player")):
		return false
	if not (data["version"] is int or data["version"] is float):
		return false
	var p: Variant = data["player"]
	if not (p is Dictionary):
		return false
	var pd: Dictionary = p
	var required_ints: Array[String] = ["coins", "study_points", "gacha_points", "match3_points", "td_points"]
	for key in required_ints:
		if not pd.has(key) or not (pd[key] is int or pd[key] is float):
			return false
	var required_arrays: Array[String] = ["unlocked_costumes", "unlocked_modules", "gacha_records"]
	for key in required_arrays:
		if not pd.has(key) or not (pd[key] is Array):
			return false
	var required_dicts: Array[String] = ["equipped", "pity_progress", "settings"]
	for key in required_dicts:
		if not pd.has(key) or not (pd[key] is Dictionary):
			return false
	return true

func migrate(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	var p: Dictionary = out.get("player", {})
	if not out.has("version"):
		out["version"] = 1
	if int(out["version"]) < 2:
		if not p.has("equipped"):
			p["equipped"] = {}
		if not p.has("gacha_records"):
			p["gacha_records"] = []
		if not p.has("pity_progress"):
			p["pity_progress"] = {}
		if not p.has("settings"):
			p["settings"] = {"sync_enabled": false}
		if not p.has("has_unsynced_changes"):
			p["has_unsynced_changes"] = true
		if not p.has("match3_points"):
			p["match3_points"] = 0
		if not p.has("td_points"):
			p["td_points"] = 0
		out["version"] = SAVE_VERSION
		out["player"] = p
	return out

func get_save_version() -> int:
	return SAVE_VERSION

func _load_default() -> PlayerData:
	var raw: Dictionary = {}
	if FileAccess.file_exists(DEFAULT_PATH):
		var f: FileAccess = FileAccess.open(DEFAULT_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				raw = parsed.get("player", parsed)
	current_data = PlayerData.new()
	current_data.from_dict(raw)
	return current_data
