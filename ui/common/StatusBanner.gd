class_name StatusBanner
extends Label

func show_message(text: String, is_error: bool = false) -> void:
	self.text = text
	add_theme_color_override("font_color", Color("#f17864") if is_error else Color("#7ee08a"))
