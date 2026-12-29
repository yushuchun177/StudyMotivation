extends Node

signal popup_closed()

var _layer: CanvasLayer
var _top_bar: PanelContainer
var _title_label: Label
var _back_button: Button
var _points_label: Label
var _sync_label: Label
var _status_label: Label
var _loading_panel: PanelContainer
var _popup: PanelContainer
var _tooltip: Label
var _connected: bool = false

func _ready() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 10
	add_child(_layer)
	_build_top_bar()
	_build_loading()
	_build_tooltip()
	call_deferred("_connect_signals")

func _connect_signals() -> void:
	var gm: Node = get_node_or_null("/root/GameManager")
	if _connected or gm == null:
		return
	_connected = true
	gm.state_changed.connect(_on_state_changed)
	GameManager.player_data_loaded.connect(func(_d: PlayerData) -> void: _refresh_points())
	GameManager.sync_status_changed.connect(func(status: String, detail: String) -> void:
		_sync_label.text = "同步：" + status + " · " + detail
	)
	DataManager.data_changed.connect(_refresh_points)
	_refresh_points()
	_on_state_changed(GameManager.screen.get_screen())

func _build_top_bar() -> void:
	_top_bar = PanelContainer.new()
	_top_bar.position = Vector2(0, 0)
	_top_bar.custom_minimum_size = Vector2(720, 140)
	_top_bar.add_theme_stylebox_override("panel", UIStyle.panel_style(12.0, Color("#162033"), UIStyle.BORDER, 0))
	_layer.add_child(_top_bar)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_top_bar.add_child(v)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)

	_back_button = Button.new()
	_back_button.text = "返回"
	_back_button.custom_minimum_size = Vector2(96, 52)
	_back_button.visible = false
	UIStyle.style_button(_back_button, UIStyle.CYAN, 52.0)
	_back_button.pressed.connect(func() -> void: GameManager.change_screen("lobby"))
	row.add_child(_back_button)

	_title_label = Label.new()
	_title_label.text = "大厅"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_theme_font_size_override("font_size", 26)
	row.add_child(_title_label)

	_points_label = Label.new()
	_points_label.add_theme_font_size_override("font_size", 15)
	v.add_child(_points_label)

	var sync_row: HBoxContainer = HBoxContainer.new()
	sync_row.add_theme_constant_override("separation", 8)
	v.add_child(sync_row)

	_sync_label = Label.new()
	_sync_label.text = "同步：offline · 离线模式（仅本地存档）"
	_sync_label.add_theme_font_size_override("font_size", 14)
	_sync_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sync_row.add_child(_sync_label)

	var sync_btn: Button = Button.new()
	sync_btn.text = "同步"
	sync_btn.custom_minimum_size = Vector2(80, 34)
	UIStyle.style_button(sync_btn, UIStyle.CYAN, 34.0)
	sync_btn.pressed.connect(func() -> void:
		if GameManager.sync_service != null:
			var st: Dictionary = GameManager.sync_service.sync()
			show_status("同步：" + str(st["detail"]), str(st["state"]) == "error")
	)
	sync_row.add_child(sync_btn)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.add_theme_font_size_override("font_size", 14)
	v.add_child(_status_label)

func _build_loading() -> void:
	_loading_panel = PanelContainer.new()
	_loading_panel.position = Vector2(180, 560)
	_loading_panel.custom_minimum_size = Vector2(360, 120)
	var l: Label = Label.new()
	l.name = "Message"
	l.text = "加载中..."
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_panel.add_child(l)
	_loading_panel.visible = false
	_layer.add_child(_loading_panel)

func _build_tooltip() -> void:
	_tooltip = Label.new()
	_tooltip.position = Vector2(16, 1220)
	_tooltip.custom_minimum_size = Vector2(688, 44)
	_tooltip.visible = false
	_layer.add_child(_tooltip)

func _refresh_points() -> void:
	if _points_label == null:
		return
	_points_label.text = "学习 %d   抽卡 %d   消消乐 %d   塔防 %d" % [
		DataManager.get_points("study"),
		DataManager.get_points("gacha"),
		DataManager.get_points("match3"),
		DataManager.get_points("td")
	]

func _on_state_changed(new_state: String) -> void:
	if _title_label == null:
		return
	_title_label.text = GameManager.get_module_title(new_state)
	# 返回按钮由各模块场景统一放置，顶部栏不重复显示
	_back_button.visible = false
	_refresh_points()

func show_loading(text: String = "加载中...") -> void:
	if _loading_panel == null:
		return
	_loading_panel.get_node("Message").text = text
	_loading_panel.visible = true

func hide_loading() -> void:
	if _loading_panel != null:
		_loading_panel.visible = false

func show_popup(title: String, content: String) -> void:
	if _popup == null:
		_popup = ModalPopup.new()
		_layer.add_child(_popup)
	_popup.show_modal(title, content)

func show_tooltip(text: String) -> void:
	if _tooltip == null:
		return
	_tooltip.text = text
	_tooltip.visible = not text.is_empty()

func show_status(text: String, is_error: bool = false) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.add_theme_color_override("font_color", Color("#f17864") if is_error else Color("#7ee08a"))

func open_module(module_name: String) -> void:
	GameManager.change_screen(module_name)

func close_module(_module_name: String = "") -> void:
	GameManager.change_screen("lobby")
