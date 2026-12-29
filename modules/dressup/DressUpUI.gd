extends Control

@onready var status_label: Label = $StatusLabel
@onready var category_bar: HBoxContainer = $Content/CategoryBar
@onready var costume_grid: GridContainer = $Content/CostumeGrid
@onready var save_button: Button = $Content/SaveButton
@onready var viewer: Control = $Content/CharacterViewer
@onready var back_button: Button = $Header/BackButton

var manager: DressUpManager
var current_category: String = "上衣"
var _category_buttons: Dictionary = {}

func _ready() -> void:
	UIStyle.style_button(back_button, UIStyle.CYAN, 56.0)
	UIStyle.style_button(save_button, UIStyle.GREEN, 68.0)
	status_label.add_theme_color_override("font_color", UIStyle.CYAN)
	manager = get_node_or_null("../DressUpManager") as DressUpManager
	if manager == null:
		manager = DressUpManager.new()
		add_child(manager)
	manager.load_costumes()
	back_button.pressed.connect(func() -> void: GameManager.change_screen("lobby"))
	save_button.pressed.connect(func() -> void:
		manager.save_outfit()
		status_label.text = "造型已保存到本地存档"
		UIManager.show_popup("保存成功", "当前装备已写入存档")
	)
	for category in manager.get_categories():
		var b: Button = Button.new()
		b.text = category
		b.custom_minimum_size = Vector2(0, 56)
		var cat: String = category
		b.pressed.connect(func() -> void:
			current_category = cat
			_refresh_slots()
		)
		category_bar.add_child(b)
		_category_buttons[category] = b
	_refresh_slots()

func _refresh_slots() -> void:
	for cat in _category_buttons.keys():
		UIStyle.style_button(_category_buttons[cat] as Button,
			UIStyle.ACCENT if cat == current_category else UIStyle.PANEL_HI, 56.0)
	for c in costume_grid.get_children():
		c.queue_free()
	var equipped: Dictionary = manager.get_current_outfit()
	for data in manager.get_costumes_by_category(current_category):
		var slot: CostumeSlot = CostumeSlot.new()
		var id: String = data.costume_id
		var unlocked: bool = DataManager.is_costume_unlocked(id)
		slot.setup(data, unlocked, str(equipped.get(current_category, "")) == id)
		slot.pressed.connect(func() -> void:
			if not unlocked:
				UIManager.show_popup("未解锁", "%s（%s）需通过抽卡获得" % [data.name, data.rarity])
				return
			if manager.equip_costume(id):
				(viewer as CharacterViewer).refresh_view()
				status_label.text = "已装备：" + data.name
				_refresh_slots()
		)
		costume_grid.add_child(slot)
	status_label.text = "分类：%s · 已解锁 %d 件" % [current_category, DataManager.get_player_data().unlocked_costumes.size()]
