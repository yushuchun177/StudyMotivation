extends Control

@onready var manager: TowerDefenseManager = $TowerDefenseManager
@onready var ui: TowerDefenseUI = $TowerDefenseUI
@onready var status_label: Label = $StatusLabel
@onready var back_button: Button = $Header/BackButton
@onready var field: TowerField = $PathPlaceholder

var _level: Dictionary = {}

func _ready() -> void:
	UIStyle.style_button(back_button, UIStyle.CYAN, 56.0)
	back_button.pressed.connect(func() -> void: GameManager.change_screen("lobby"))
	var levels: Array[Dictionary] = DataManager.get_td_levels()
	_level = levels[0] if not levels.is_empty() else {}
	manager.load_level(_level)
	field.setup(manager)
	field.custom_minimum_size = Vector2(688, 600)
	field.queue_redraw()
	ui.start_wave_button.pressed.connect(func() -> void:
		manager.start_wave()
		status_label.text = manager.message
	)
	ui.get_node("BuildBar/ArrowButton").pressed.connect(func() -> void: _select_build("arrow"))
	ui.get_node("BuildBar/FrostButton").pressed.connect(func() -> void: _select_build("frost"))
	ui.get_node("BuildBar/CannonButton").pressed.connect(func() -> void: _select_build("cannon"))
	ui.upgrade_button.pressed.connect(func() -> void:
		if manager.upgrade_selected():
			status_label.text = manager.message
			field.queue_redraw()
		else:
			UIManager.show_popup("升级失败", manager.message)
	)
	ui.sell_button.pressed.connect(func() -> void:
		if manager.sell_selected():
			status_label.text = manager.message
			field.queue_redraw()
	)
	manager.resource_changed.connect(func(_g: int, _l: int) -> void: _refresh_labels())
	manager.wave_changed.connect(func(_w: int) -> void: _refresh_labels())
	manager.tower_changed.connect(func() -> void:
		ui.upgrade_button.disabled = manager.selected_tower == null
		ui.sell_button.disabled = manager.selected_tower == null
		field.queue_redraw()
	)
	manager.game_over_signal.connect(func(is_victory: bool) -> void:
		_refresh_labels()
		UIManager.show_popup("塔防结算", "%s
波次 %d / %d
塔防积分：%d" % [
			"守关成功！奖励 +50 积分" if is_victory else "核心失守",
			manager.wave, int(_level.get("waves", 5)), DataManager.get_points("td")
		])
	)
	_select_build("arrow")
	_refresh_labels()
	status_label.text = manager.message

func _select_build(tower_type: String) -> void:
	manager.pending_build_type = tower_type
	var cfg: Dictionary = manager.tower_configs.get(tower_type, {})
	status_label.text = "当前建造：%s（%d 金），点击地图建造点放置" % [str(cfg.get("name", tower_type)), int(cfg.get("cost", 0))]

func _refresh_labels() -> void:
	ui.update_labels(manager.wave, manager.lives, manager.gold, int(_level.get("waves", 5)))
