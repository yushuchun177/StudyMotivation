extends Control

@onready var nickname_label: Label = $Content/NicknameLabel
@onready var sync_label: Label = $Content/SyncLabel
@onready var status_label: Label = $Content/StatusLabel
@onready var points_display: PointsDisplay = $Content/PointsPanel/PointsDisplay

func _ready() -> void:
	var modules: Dictionary = {
		"StudyButton": "study",
		"DressUpButton": "dressup",
		"GachaButton": "gacha",
		"Match3Button": "match3",
		"TowerDefenseButton": "towerdefense"
	}
	var accents: Dictionary = {
		"StudyButton": UIStyle.CYAN,
		"DressUpButton": UIStyle.PURPLE,
		"GachaButton": UIStyle.ACCENT,
		"Match3Button": UIStyle.GREEN,
		"TowerDefenseButton": UIStyle.RED
	}
	for btn_name in modules.keys():
		var b: Button = get_node_or_null("Content/ModuleButtons/" + btn_name) as Button
		if b != null:
			var target: String = str(modules[btn_name])
			UIStyle.style_button(b, accents.get(btn_name, UIStyle.ACCENT), 80.0)
			b.pressed.connect(func() -> void: GameManager.change_screen(target))
	nickname_label.add_theme_font_size_override("font_size", 30)
	nickname_label.add_theme_color_override("font_color", UIStyle.ACCENT)
	var panel_node: PanelContainer = get_node_or_null("Content/PointsPanel") as PanelContainer
	if panel_node != null:
		panel_node.add_theme_stylebox_override("panel", UIStyle.panel_style(16.0, UIStyle.PANEL, UIStyle.CYAN, 12))
	status_label.add_theme_color_override("font_color", UIStyle.MUTED)
	sync_label.add_theme_color_override("font_color", UIStyle.GREEN)
	GameManager.player_data_loaded.connect(_refresh_data)
	GameManager.sync_status_changed.connect(func(status: String, detail: String) -> void:
		sync_label.text = "同步状态：%s（%s）" % [status, detail]
	)
	DataManager.config_error.connect(func(path: String) -> void:
		status_label.text = "配置缺失，使用文字占位：" + path.get_file()
	)
	_refresh_data()
	if not DataManager.missing_files.is_empty():
		status_label.text = "缺失 %d 个配置文件，已使用文字占位" % DataManager.missing_files.size()

func _refresh_data(_data: PlayerData = null) -> void:
	var data: PlayerData = DataManager.get_player_data()
	nickname_label.text = "昵称：" + data.nickname
	points_display.refresh()
	sync_label.text = "同步状态：%s（%s）" % [GameManager.sync_status, GameManager.sync_detail]
