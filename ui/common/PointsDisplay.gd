class_name PointsDisplay
extends VBoxContainer

var _labels: Dictionary = {}

func _ready() -> void:
	for key in ["study", "gacha", "match3", "td", "coins"]:
		var l: Label = Label.new()
		l.add_theme_font_size_override("font_size", 16)
		_labels[key] = l
		add_child(l)
	refresh()

func refresh() -> void:
	if _labels.is_empty():
		return
	var names: Dictionary = {"study": "学习积分", "gacha": "抽卡积分", "match3": "消消乐积分", "td": "塔防积分", "coins": "金币"}
	for key in _labels.keys():
		(_labels[key] as Label).text = "%s：%d" % [names[key], DataManager.get_points(key)]
