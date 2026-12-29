class_name SyncService
extends RefCounted

const MAX_RETRY: int = 3

var client: SupabaseClient
var state: String = "offline"
var detail: String = "离线模式（仅本地存档）"
var retry_count: int = 0


func _init(supabase_client: SupabaseClient = null) -> void:
	client = supabase_client
	if client != null:
		client.sync_finished.connect(_on_sync_finished)
		client.conflict_found.connect(_on_conflict_found)
		if client.net != null:
			client.net.sync_status_changed.connect(_on_net_status)


func sync() -> Dictionary:
	if client == null or client.net == null or client.net.offline_mode:
		state = "offline"
		detail = "离线模式（仅本地存档）"
		_emit_status()
		return get_status()
	retry_count = 0
	state = "pending"
	detail = "正在同步"
	_emit_status()
	client.sync_player_data()
	return get_status()


func retry() -> Dictionary:
	if retry_count >= MAX_RETRY:
		state = "error"
		detail = "重试次数已达上限"
		_emit_status()
		return get_status()
	retry_count += 1
	if client != null and client.net != null:
		if not client.net.retry_last():
			return get_status()
	return get_status()


func get_status() -> Dictionary:
	return {"state": state, "detail": detail, "retry_count": retry_count}


func _on_sync_finished(new_state: String, new_detail: String) -> void:
	state = new_state
	detail = new_detail
	_emit_status()


func _on_conflict_found(fields: Array[String]) -> void:
	state = "conflict"
	detail = "冲突字段：" + ", ".join(fields)
	_emit_status()


func _on_net_status(status: String, status_detail: String) -> void:
	if status == "retry" or status == "offline" or status == "error":
		state = status
		detail = status_detail


func _emit_status() -> void:
	if client != null and client.net != null:
		client.net.sync_status_changed.emit(state, detail)
