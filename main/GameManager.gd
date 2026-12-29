extends Node

signal state_changed(new_state: String)
signal player_data_loaded(data: PlayerData)
signal module_entered(module_name: String)
signal module_exited(module_name: String)
signal sync_status_changed(status: String, detail: String)

const MODULE_TITLES: Dictionary = {
	"lobby": "大厅",
	"loading": "加载中",
	"study": "答题",
	"dressup": "换装",
	"gacha": "抽卡",
	"match3": "消消乐",
	"towerdefense": "塔防"
}

const SCREEN_SCENES: Dictionary = {
	"loading": "res://ui/scenes/LoadingScene.tscn",
	"lobby": "res://ui/scenes/LobbyScene.tscn",
	"study": "res://modules/study/StudyScene.tscn",
	"dressup": "res://modules/dressup/DressUpScene.tscn",
	"gacha": "res://modules/gacha/GachaScene.tscn",
	"match3": "res://modules/match3/Match3Scene.tscn",
	"towerdefense": "res://modules/towerdefense/TowerDefenseScene.tscn"
}

var state: GameState = GameState.new()
var screen: ScreenState = ScreenState.new()
var player_state: PlayerState = PlayerState.new()
var sync_status: String = "offline"
var sync_detail: String = "离线模式（仅本地存档）"
var supabase: SupabaseClient = null
var sync_service: SyncService = null

func _ready() -> void:
	supabase = SupabaseClient.new(NetManager)
	sync_service = SyncService.new(supabase)
	NetManager.sync_status_changed.connect(set_sync_status)
	screen.screen_changed.connect(_on_screen_changed)
	SaveManager.save_state_changed.connect(_on_save_state_changed)
	call_deferred("start_game")

func start_game() -> void:
	var data: PlayerData = SaveManager.load_save()
	DataManager.setup(data)
	player_state.bind(DataManager.get_player_data())
	player_data_loaded.emit(data)
	if SaveManager.last_error.is_empty():
		UIManager.show_status("本地存档已读取", false)
	else:
		UIManager.show_status(SaveManager.last_error, true)
	screen.set_screen("lobby")
	state.set_phase(GameState.Phase.LOBBY)
	state_changed.emit("lobby")
	if bool(NetManager.config.get("auto_sync_on_start", true)):
		sync_service.sync()

func change_screen(screen_name: String) -> void:
	if not SCREEN_SCENES.has(screen_name) or screen.is_screen(screen_name):
		return
	module_exited.emit(screen.get_screen())
	screen.set_screen(screen_name)
	state.set_module("" if screen_name == "lobby" else screen_name)
	module_entered.emit(screen_name)
	state_changed.emit(screen_name)

func get_player_state() -> PlayerState:
	return player_state

func notify_data_changed() -> void:
	if not SaveManager.save_save():
		UIManager.show_status("保存失败：" + SaveManager.last_error, true)
	else:
		UIManager.show_status("已自动保存", false)
	NetManager.mark_dirty()
	if not NetManager.offline_mode:
		sync_service.sync()
	player_data_loaded.emit(DataManager.get_player_data())
	state_changed.emit(screen.get_screen())

func get_module_title(screen_name: String) -> String:
	return str(MODULE_TITLES.get(screen_name, screen_name))

func get_screen_scene(screen_name: String) -> String:
	return str(SCREEN_SCENES.get(screen_name, ""))

func set_sync_status(status: String, detail: String) -> void:
	sync_status = status
	sync_detail = detail
	sync_status_changed.emit(status, detail)

func _on_screen_changed(new_screen: String) -> void:
	state_changed.emit(new_screen)

func _on_save_state_changed(save_state: String) -> void:
	match save_state:
		"error": UIManager.show_status("存档异常：" + SaveManager.last_error, true)
		"saved": UIManager.show_status("已自动保存", false)
		"loaded": UIManager.show_status("存档已读取", false)
