extends Node

signal sync_status_changed(status: String, detail: String)
signal request_completed(method: String, path: String, response: Dictionary)
signal request_failed(method: String, path: String, error_code: int)

const MAX_RETRY: int = 3
const CONFIG_PATH: String = "res://data/net/supabase_config.json"

var config: Dictionary = {}
var provider: String = "leancloud"
var base_url: String = ""
var anon_key: String = ""
var app_id: String = ""
var app_key: String = ""
var lc_class: String = "Player"
var table: String = "players"
var id_field: String = "player_id"
var require_auth: bool = false
var timeout: float = 10.0

var is_authenticated: bool = false
var access_token: String = ""
var offline_mode: bool = true
var dirty: bool = false
var retry_count: int = 0

var _http: HTTPRequest
var _http_busy: bool = false
var _queue: Array[Dictionary] = []
var _pending_method: String = ""
var _pending_path: String = ""
var _pending_payload: Dictionary = {}
var _last_method: String = ""
var _last_path: String = ""
var _last_payload: Dictionary = {}


func _ready() -> void:
	_http = HTTPRequest.new()
	_http.name = "HTTPRequest"
	if "timeout" in _http:
		_http.timeout = timeout
	add_child(_http)
	_http.request_completed.connect(_on_http_completed)
	reload_config()


func reload_config() -> void:
	config = _read_config(CONFIG_PATH)
	provider = str(config.get("provider", "leancloud")).strip_edges().to_lower()
	if provider != "supabase":
		provider = "leancloud"
	base_url = str(config.get("url", "")).strip_edges().trim_suffix("/")
	anon_key = str(config.get("anon_key", "")).strip_edges()
	app_id = str(config.get("app_id", "")).strip_edges()
	app_key = str(config.get("app_key", "")).strip_edges()
	lc_class = str(config.get("class_name", "Player")).strip_edges()
	if lc_class.is_empty():
		lc_class = "Player"
	table = str(config.get("table", "players")).strip_edges()
	if table.is_empty():
		table = "players"
	id_field = str(config.get("id_field", "player_id")).strip_edges()
	if id_field.is_empty():
		id_field = "player_id"
	require_auth = bool(config.get("require_auth", false))
	timeout = maxf(1.0, float(config.get("timeout", 10.0)))
	if _http != null and "timeout" in _http:
		_http.timeout = timeout
	_refresh_offline_mode()


func _read_config(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}


func _refresh_offline_mode() -> void:
	var url_ok: bool = base_url.begins_with("https://") or base_url.begins_with("http://")
	var key_ok: bool = (not app_id.is_empty() and not app_key.is_empty()) if provider == "leancloud" else not anon_key.is_empty()
	var auth_ok: bool = not require_auth or is_authenticated
	offline_mode = not (url_ok and key_ok and auth_ok)
	if offline_mode:
		sync_status_changed.emit("offline", _offline_reason())
	else:
		sync_status_changed.emit("ready", "云服务已连接配置")


func _offline_reason() -> String:
	var url_ok: bool = base_url.begins_with("https://") or base_url.begins_with("http://")
	if provider == "leancloud":
		if not url_ok or app_id.is_empty() or app_key.is_empty():
			return "未配置 LeanCloud，使用本地存档"
		return "离线模式，使用本地存档"
	if not url_ok or anon_key.is_empty():
		return "未配置 Supabase，使用本地存档"
	if require_auth and not is_authenticated:
		return "未登录，使用本地存档"
	return "离线模式，使用本地存档"


func mark_dirty() -> void:
	dirty = true
	if offline_mode or (require_auth and not is_authenticated):
		sync_status_changed.emit("offline", _offline_reason())
	else:
		sync_status_changed.emit("pending", "本地有未上传修改")


func set_access_token(token: String) -> void:
	access_token = token.strip_edges()
	is_authenticated = not access_token.is_empty()
	_refresh_offline_mode()


func clear_session() -> void:
	access_token = ""
	is_authenticated = false
	_refresh_offline_mode()


func set_online(online: bool) -> void:
	if not online:
		offline_mode = true
		sync_status_changed.emit("offline", "无网络，使用本地存档")
	else:
		_refresh_offline_mode()


@warning_ignore("native_method_override")
func get(path: StringName = &"") -> Variant:
	request_get(String(path))
	return null


func request_get(path: String, params: Dictionary = {}) -> void:
	_dispatch("GET", path, params)


func post(path: String, body: Dictionary = {}) -> void:
	_dispatch("POST", path, body)


func patch(path: String, body: Dictionary = {}) -> void:
	_dispatch("PATCH", path, body)


func put(path: String, body: Dictionary = {}) -> void:
	_dispatch("PUT", path, body)


func delete(path: String) -> void:
	_dispatch("DELETE", path, {})


func retry_last() -> bool:
	if retry_count >= MAX_RETRY or _last_method.is_empty():
		sync_status_changed.emit("error", "重试次数已达上限")
		return false
	retry_count += 1
	sync_status_changed.emit("retry", "第 %d 次重试" % retry_count)
	_dispatch(_last_method, _last_path, _last_payload)
	return true


func reset_retry() -> void:
	retry_count = 0


func _dispatch(method: String, path: String, payload: Dictionary) -> void:
	_last_method = method
	_last_path = path
	_last_payload = payload.duplicate(true)
	if offline_mode or (require_auth and not is_authenticated):
		request_failed.emit(method, path, ERR_UNCONFIGURED)
		sync_status_changed.emit("offline", _offline_reason())
		return
	if _http == null or _http_busy:
		_queue.append({"method": method, "path": path, "payload": payload.duplicate(true)})
		sync_status_changed.emit("pending", "请求排队中")
		return
	_send(method, path, payload)


func _send(method: String, path: String, payload: Dictionary) -> void:
	_pending_method = method
	_pending_path = path
	_pending_payload = payload.duplicate(true)

	var url: String = base_url + "/" + path.trim_prefix("/")
	var query: String = str(payload.get("_query", "")).strip_edges()
	if not query.is_empty():
		url += ("&" if "?" in url else "?") + query

	var headers: PackedStringArray
	if provider == "leancloud":
		headers = PackedStringArray([
			"X-LC-Id: " + app_id,
			"X-LC-Key: " + app_key,
			"Accept: application/json",
			"Content-Type: application/json"
		])
	else:
		var auth_token: String = access_token if not access_token.is_empty() else anon_key
		headers = PackedStringArray([
			"apikey: " + anon_key,
			"Authorization: Bearer " + auth_token,
			"Accept: application/json",
			"Content-Type: application/json"
		])
	var prefer: String = str(payload.get("_prefer", "")).strip_edges()
	if not prefer.is_empty():
		headers.append("Prefer: " + prefer)

	var body_text: String = ""
	if method == "POST" or method == "PATCH" or method == "PUT":
		var raw_body: Variant = payload.get("body", {})
		var body: Dictionary = raw_body if raw_body is Dictionary else {}
		var clean_body: Dictionary = {}
		for k in body.keys():
			if not str(k).begins_with("_"):
				clean_body[str(k)] = body[k]
		body_text = JSON.stringify(clean_body)

	var verb: int = HTTPClient.METHOD_GET
	match method:
		"POST": verb = HTTPClient.METHOD_POST
		"PATCH": verb = HTTPClient.METHOD_PATCH
		"PUT": verb = HTTPClient.METHOD_PUT
		"DELETE": verb = HTTPClient.METHOD_DELETE

	_http_busy = true
	var err: Error = _http.request(url, headers, verb, body_text)
	if err != OK:
		_http_busy = false
		_sync_failed(err)


func _on_http_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_http_busy = false
	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
		reset_retry()
		var text: String = body.get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(text) if not text.is_empty() else {}
		var response: Dictionary = {
			"ok": true,
			"code": response_code,
			"body": parsed if parsed != null else {},
			"raw": text
		}
		_pending_method = ""
		_pending_path = ""
		_pending_payload.clear()
		request_completed.emit(_last_method, _last_path, response)
		_drain_queue()
		return
	_sync_failed(response_code if response_code > 0 else result)


func _sync_failed(code: int) -> void:
	request_failed.emit(_last_method, _last_path, code)
	if code >= 400 and code < 500:
		sync_status_changed.emit("error", "请求被拒绝（HTTP %d），数据保留在本地" % code)
		_pending_method = ""
		_pending_path = ""
		_pending_payload.clear()
		_drain_queue()
		return
	if retry_count < MAX_RETRY and not _last_method.is_empty():
		var next_try: int = retry_count + 1
		retry_count = next_try
		sync_status_changed.emit("retry", "网络异常，第 %d 次重试" % next_try)
		var t: SceneTreeTimer = get_tree().create_timer(0.6)
		t.timeout.connect(func() -> void:
			if not _last_method.is_empty():
				_dispatch(_last_method, _last_path, _last_payload)
		)
	else:
		sync_status_changed.emit("error", "同步失败，数据保留在本地")
		_pending_method = ""
		_pending_path = ""
		_pending_payload.clear()
		_drain_queue()


func _drain_queue() -> void:
	if _queue.is_empty() or _http == null or _http_busy:
		return
	var item: Dictionary = _queue.pop_front()
	_dispatch(str(item["method"]), str(item["path"]), item["payload"])
