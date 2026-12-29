extends Control

@onready var status_label: Label = $StatusLabel
@onready var pool_normal: Button = $Content/PoolButtons/NormalPoolButton
@onready var pool_limited: Button = $Content/PoolButtons/LimitedPoolButton
@onready var single_button: Button = $Content/DrawButtons/SingleButton
@onready var ten_button: Button = $Content/DrawButtons/TenButton
@onready var result_display: GachaResultDisplay = $Content/ResultDisplay
@onready var back_button: Button = $Header/BackButton

var manager: GachaManager

func _ready() -> void:
	UIStyle.style_button(back_button, UIStyle.CYAN, 56.0)
	status_label.add_theme_color_override("font_color", UIStyle.CYAN)
	manager = get_node_or_null("../GachaManager") as GachaManager
	if manager == null:
		manager = GachaManager.new()
		add_child(manager)
	manager.load_pools()
	back_button.pressed.connect(func() -> void: GameManager.change_screen("lobby"))
	pool_normal.pressed.connect(func() -> void: _select("pool_dress_normal"))
	pool_limited.pressed.connect(func() -> void: _select("pool_dress_limited"))
	single_button.pressed.connect(func() -> void: perform_draw(1))
	ten_button.pressed.connect(func() -> void: perform_draw(10))
	manager.draw_completed.connect(func(results: Array[Dictionary]) -> void:
		result_display.show_result(results)
		_refresh_status("抽卡完成，共 %d 件" % results.size())
	)
	manager.draw_failed.connect(func(reason: String) -> void:
		UIManager.show_popup("抽卡失败", reason)
		_refresh_status(reason)
	)
	_select(manager.current_pool_id)

func _select(pool_id: String) -> void:
	if not manager.select_pool(pool_id):
		return
	var pool: GachaPoolData = manager.get_current_pool()
	UIStyle.style_button(pool_normal, UIStyle.CYAN if pool_id == "pool_dress_normal" else UIStyle.PANEL_HI, 76.0)
	UIStyle.style_button(pool_limited, UIStyle.PURPLE if pool_id == "pool_dress_limited" else UIStyle.PANEL_HI, 76.0)
	single_button.text = "单抽 · %d 积分" % pool.cost_single
	ten_button.text = "十连 · %d 积分" % pool.cost_ten
	UIStyle.style_button(single_button, UIStyle.ACCENT, 84.0)
	UIStyle.style_button(ten_button, UIStyle.GOLD, 84.0)
	_refresh_status("已选择：" + pool.pool_name)

func perform_draw(times: int) -> void:
	var pool: GachaPoolData = manager.get_current_pool()
	if pool == null:
		return
	var cost: int = pool.cost_single if times == 1 else pool.cost_ten
	if not manager.can_afford(cost):
		UIManager.show_popup("积分不足", "需要 %d 抽卡积分" % cost)
		return
	if times == 1:
		manager.draw_single()
	else:
		manager.draw_ten()

func _refresh_status(msg: String) -> void:
	var pool: GachaPoolData = manager.get_current_pool()
	var pity: int = DataManager.get_pity(pool.pool_id) if pool != null else 0
	var threshold: int = pool.pity_threshold if pool != null else 10
	status_label.text = "%s · 抽卡积分 %d · 保底 %d/%d" % [
		msg, DataManager.get_points("gacha"), pity, threshold
	]
