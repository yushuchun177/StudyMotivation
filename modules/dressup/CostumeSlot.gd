class_name CostumeSlot
extends Button

var costume_data: CostumeData = null

func setup(data: CostumeData, is_unlocked: bool, is_equipped: bool) -> void:
	costume_data = data
	custom_minimum_size = Vector2(0, 76)
	text = "%s  [%s]%s" % [
		data.name, data.rarity,
		" · 已装备" if is_equipped else (" · 未解锁" if not is_unlocked else "")
	]
	tooltip_text = data.description
	disabled = false
	var accent: Color = UIStyle.GREEN if is_equipped else (data.placeholder_color if is_unlocked else UIStyle.BORDER.darkened(0.2))
	UIStyle.style_button(self, accent, 76.0)
	_load_icon(data.icon_path)

func _load_icon(icon_path: String) -> void:
	# 资源路径字段保留，文件不存在时自动回落文字占位，不崩溃
	if UIStyle.safe_texture(icon_path) == null:
		return
	# TODO: 后续阶段接入真实图标纹理；Demo 统一文字占位
	return
