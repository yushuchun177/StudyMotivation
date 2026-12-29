class_name CharacterViewer
extends Control

var _base: ColorRect
var _layers: Dictionary = {}
var _labels: Dictionary = {}

func _ready() -> void:
	_base = ColorRect.new()
	_base.color = Color("#26334d")
	_base.custom_minimum_size = Vector2(240, 340)
	add_child(_base)
	for category in CostumeData.CATEGORIES:
		var box: ColorRect = ColorRect.new()
		box.visible = false
		box.custom_minimum_size = Vector2(200, 44)
		add_child(box)
		var lbl: Label = Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_theme_color_override("font_color", UIStyle.TEXT)
		add_child(lbl)
		_layers[category] = box
		_labels[category] = lbl
	refresh_view()

func set_base_character() -> void:
	if _base != null:
		_base.color = Color("#26334d")

func apply_costume(costume_data: CostumeData) -> void:
	if costume_data == null or not _layers.has(costume_data.category):
		return
	var box: ColorRect = _layers[costume_data.category] as ColorRect
	var lbl: Label = _labels[costume_data.category] as Label
	box.color = costume_data.placeholder_color
	box.visible = true
	lbl.text = "%s：%s [%s]" % [costume_data.category, costume_data.name, costume_data.rarity]
	lbl.visible = true
	_reflow()

func clear_costume(category: String) -> void:
	if _layers.has(category):
		(_layers[category] as ColorRect).visible = false
	if _labels.has(category):
		(_labels[category] as Label).visible = false
	_reflow()

func refresh_view() -> void:
	for category in CostumeData.CATEGORIES:
		clear_costume(category)
	var equipped: Dictionary = DataManager.get_equipped()
	for category in equipped.keys():
		var c: CostumeData = DataManager.get_costume(str(equipped[category]))
		if c != null:
			apply_costume(c)
	_reflow()

func _reflow() -> void:
	if _base == null:
		return
	var y: float = 0.0
	_base.position = Vector2(40, y)
	y += 350.0
	for category in CostumeData.CATEGORIES:
		var box: ColorRect = _layers[category] as ColorRect
		var lbl: Label = _labels[category] as Label
		if box.visible:
			box.position = Vector2(60, y)
			lbl.position = Vector2(60, y)
			y += 50.0
