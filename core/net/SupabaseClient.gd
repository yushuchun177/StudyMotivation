class_name SupabaseClient
extends RefCounted

signal sync_finished(state: String, detail: String)
signal conflict_found(fields: Array[String])

const ALLOWED_FIELDS: Array[String] = [
	"nickname", "coins", "study_points", "gacha_points", "match3_points", "td_points",
	"unlocked_costumes", "equipped", "gacha_records", "pity_progress",
	"unlocked_modules", "settings", "has_unsynced_changes"
]

var base_url: String = ""
var net: NetManager
var _active_op: String = ""
var _active_path: String = ""
var _lc_object_id: String = ""
var _pending_upload_body: Dictionary = {}


func _init(net_manager: NetManager = null) -> void:
	net = net_manager
	if net != null:
		net.request_completed.connect(_on_request_completed)
		net.request_failed.connect(_on_request_failed)


func _online() -> bool:
	return net != null and not net.offline_mode and (not net.require_auth or net.is_authenticated)


func sync_player_data() -> void:
	if not _online():
		if net != null:
			net.sync_status_changed.emit("offline", "离线模式，跳过网络同步")
		return
	if DataManager.get_player_data().has_unsynced_changes:
		upload_player_data()
	else:
		download_player_data()


func upload_player_data() -> bool:
	if not _online():
		return false
	var p: PlayerData = DataManager.get_player_data()
	var pid: String = _ensure_player_id(p)
	var full: Dictionary = p.to_dict()
	var clean: Dictionary = {}
	for key in ALLOWED_FIELDS:
		if key == "has_unsynced_changes":
			continue
		if full.has(key):
			clean[key] = full[key]
	clean[net.id_field] = pid
	if net.provider == "leancloud":
		_pending_upload_body = clean
		if not _lc_object_id.is_empty():
			_active_op = "upload"
			_active_path = _lc_path() + "/" + _lc_object_id
			net.put(_active_path, {"body": clean})
		else:
			_active_op = "lc_lookup"
			_active_path = _lc_path()
			net.request_get(_active_path, {"_query": _lc_where(pid)})
		return true
	var path: String = "/" + net.table
	var query: String = net.id_field + "=eq." + pid.uri_encode()
	_active_op = "upload"
	_active_path = path
	net.patch(path, {"_query": query, "_prefer": "return=representation", "body": clean})
	return true


func download_player_data() -> Dictionary:
	if not _online():
		return {}
	var p: PlayerData = DataManager.get_player_data()
	if p.has_unsynced_changes:
		net.sync_status_changed.emit("conflict", "本地有未上传修改，已阻止远端覆盖")
		return {"state": "conflict"}
	var pid: String = _ensure_player_id(p)
	var path: String = "/" + net.table
	var query: String = net.id_field + "=eq." + pid.uri_encode() + "&select=*"
	if net.provider == "leancloud":
		path = _lc_path()
		query = _lc_where(pid)
	_active_op = "download"
	_active_path = path
	net.request_get(path, {"_query": query})
	return {"state": "pending"}


func update_player_data(patch_data: Dictionary) -> bool:
	if not _online():
		return false
	var clean: Dictionary = {}
	for key in ALLOWED_FIELDS:
		if key == "has_unsynced_changes":
			continue
		if patch_data.has(key):
			clean[key] = patch_data[key]
	if clean.is_empty():
		return false
	var path: String = "/" + net.table
	_active_op = "update"
	_active_path = path
	net.patch(path, {"body": clean})
	return true


func detect_conflicts(local_data: Dictionary, remote_data: Dictionary) -> Array[String]:
	var lp: Dictionary = local_data.get("player", local_data)
	var rp: Dictionary = remote_data.get("player", remote_data)
	var conflicts: Array[String] = []
	for key in ALLOWED_FIELDS:
		if key == "has_unsynced_changes":
			continue
		if lp.has(key) and rp.has(key) and lp[key] != rp[key]:
			conflicts.append(key)
	return conflicts


func merge_strategy(conflict_fields: Array[String]) -> Dictionary:
	return {
		"policy": "local_first_no_overwrite",
		"conflict_fields": conflict_fields.duplicate(),
		"actions": [
			"保留本地未上传修改",
			"输出冲突字段供玩家确认",
			"确认后再上传或按字段合并"
		]
	}


func _lc_path() -> String:
	return "/classes/" + net.lc_class


func _lc_where(pid: String) -> String:
	return "where=" + JSON.stringify({net.id_field: pid}).uri_encode()


func _lc_extract_object_id(raw: Variant) -> String:
	if raw is Array:
		for item in raw:
			if item is Dictionary and str(item.get("objectId", "")) != "":
				return str(item["objectId"])
	elif raw is Dictionary and str(raw.get("objectId", "")) != "":
		return str(raw["objectId"])
	return ""


func _ensure_player_id(p: PlayerData) -> String:
	if not p.player_id.is_empty():
		return p.player_id
	var seed_str: String = "%d_%d_%s" % [
		int(Time.get_unix_time_from_system()),
		int(randi()),
		OS.get_unique_id()
	]
	p.player_id = "player_" + seed_str.sha256_text().substr(0, 16)
	SaveManager.save_save()
	return p.player_id


func _on_request_completed(method: String, path: String, response: Dictionary) -> void:
	if _active_op.is_empty() or path != _active_path:
		return
	var op: String = _active_op
	_active_op = ""
	_active_path = ""
	if op == "lc_lookup":
		var oid: String = _lc_extract_object_id(response.get("body", {}))
		_lc_object_id = oid
		var target_path: String = _lc_path()
		var verb: String = "POST"
		if not oid.is_empty():
			target_path += "/" + oid
			verb = "PUT"
		_active_op = "upload"
		_active_path = target_path
		if verb == "PUT":
			net.put(target_path, {"body": _pending_upload_body})
		else:
			net.post(target_path, {"body": _pending_upload_body})
		return
	if op == "upload":
		DataManager.clear_dirty()
		net.dirty = false
		SaveManager.save_save()
		sync_finished.emit("synced", "已同步到 " + _provider_name())
		return
	if op == "update":
		sync_finished.emit("synced", "字段已提交")
		return
	if op == "download":
		_apply_remote(response.get("body", {}))


func _provider_name() -> String:
	return "LeanCloud" if net != null and net.provider == "leancloud" else "Supabase"


func _apply_remote(raw: Variant) -> void:
	var remote: Dictionary = {}
	if raw is Array:
		for item in raw:
			if item is Dictionary:
				remote = item
				break
	elif raw is Dictionary:
		remote = raw
	if remote.is_empty():
		sync_finished.emit("synced", "远端暂无记录")
		return
	if net != null and net.provider == "leancloud":
		_lc_object_id = str(remote.get("objectId", _lc_object_id))
	var local: Dictionary = DataManager.get_player_data().to_dict()
	var conflicts: Array[String] = detect_conflicts(local, remote)
	var _strategy: Dictionary = merge_strategy(conflicts)
	var merged: Dictionary = {}
	for key in ALLOWED_FIELDS:
		if key == "has_unsynced_changes" or not remote.has(key):
			continue
		if conflicts.has(key):
			merged[key] = local.get(key)
		else:
			merged[key] = remote[key]
	merged["player_id"] = DataManager.get_player_data().player_id
	merged["has_unsynced_changes"] = not conflicts.is_empty()
	DataManager.get_player_data().from_dict(merged)
	net.dirty = not conflicts.is_empty()
	SaveManager.save_save()
	if not conflicts.is_empty():
		conflict_found.emit(conflicts)
		sync_finished.emit("conflict", "冲突字段保留本地：" + ", ".join(conflicts))
	else:
		sync_finished.emit("synced", "已从 " + _provider_name() + " 拉取")


func _on_request_failed(_method: String, path: String, error_code: int) -> void:
	if _active_op.is_empty() or path != _active_path:
		return
	var final_failure: bool = (error_code >= 400 and error_code < 500) or net.retry_count >= NetManager.MAX_RETRY
	if not final_failure:
		return
	_active_op = ""
	_active_path = ""
	sync_finished.emit("error", "同步失败（%d），本地数据未改动" % error_code)
