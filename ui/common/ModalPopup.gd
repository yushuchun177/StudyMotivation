class_name ModalPopup
extends PanelContainer

signal popup_closed()

var _title_label: Label
var _content_label: Label

func _init() -> void:
	position = Vector2(80, 420)
	custom_minimum_size = Vector2(560, 320)
	add_theme_stylebox_override("panel", UIStyle.panel_style(20.0, UIStyle.PANEL, UIStyle.CYAN, 14))

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	add_child(v)
	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 24)
	v.add_child(_title_label)
	_content_label = Label.new()
	_content_label.add_theme_font_size_override("font_size", 16)
	_content_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_content_label)
	var b: Button = Button.new()
	b.text = "确定"
	UIStyle.style_button(b, UIStyle.CYAN, 56.0)
	b.pressed.connect(_close)
	v.add_child(b)
	visible = false

func show_modal(title: String, content: String) -> void:
	_title_label.text = title
	_content_label.text = content
	visible = true

func _close() -> void:
	visible = false
	popup_closed.emit()
