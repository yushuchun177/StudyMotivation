class_name UIStyle
extends RefCounted
## 统一基础 UI 样式。全部使用 Godot 原生 StyleBoxFlat 与 Control，无外部资源。

const BG := Color("#0f1624")
const PANEL := Color("#1b2538")
const PANEL_HI := Color("#26334d")
const BORDER := Color("#3b4b6b")
const TEXT := Color("#e9eef8")
const MUTED := Color("#9aa9c2")
const ACCENT := Color("#f2c14e")
const CYAN := Color("#5ec8d8")
const RED := Color("#f17864")
const GREEN := Color("#7ee08a")
const PURPLE := Color("#b892ff")
const GOLD := Color("#e8b84b")

const TOUCH_HEIGHT: float = 60.0

static func panel_style(padding: float = 14.0, bg: Color = PANEL,
		border: Color = BORDER, radius: int = 12) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = padding
	sb.content_margin_right = padding
	sb.content_margin_top = padding
	sb.content_margin_bottom = padding
	return sb

static func make_panel(padding: float = 14.0, bg: Color = PANEL,
		border: Color = BORDER, radius: int = 12) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_style(padding, bg, border, radius))
	return p

static func style_button(b: Button, accent: Color = ACCENT, min_h: float = TOUCH_HEIGHT) -> void:
	b.custom_minimum_size = Vector2(b.custom_minimum_size.x, maxf(b.custom_minimum_size.y, min_h))
	var normal: StyleBoxFlat = panel_style(10.0, PANEL_HI, accent, 10)
	var hover: StyleBoxFlat = panel_style(10.0, accent.darkened(0.35), accent.lightened(0.15), 10)
	var pressed: StyleBoxFlat = panel_style(10.0, accent.darkened(0.15), accent, 10)
	var disabled: StyleBoxFlat = panel_style(10.0, Color("#151d2c"), BORDER.darkened(0.3), 10)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", 18)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color("#ffffff"))
	b.add_theme_color_override("font_pressed_color", BG)
	b.add_theme_color_override("font_disabled_color", MUTED.darkened(0.3))

static func make_button(text: String, accent: Color = ACCENT, min_size: Vector2 = Vector2(0, TOUCH_HEIGHT)) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	style_button(b, accent, min_size.y)
	return b

static func make_label(text: String, size: int = 16, color: Color = TEXT, bold: bool = false) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

static func make_title(text: String, size: int = 26, color: Color = ACCENT) -> Label:
	var l: Label = make_label(text, size, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func make_card(title_text: String, body_text: String, accent: Color = CYAN) -> PanelContainer:
	var card: PanelContainer = make_panel(14.0, PANEL_HI, border_for(accent), 10)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	v.add_child(make_label(title_text, 17, accent))
	v.add_child(make_label(body_text, 14, MUTED))
	return card

static func border_for(accent: Color) -> Color:
	return Color(BORDER.r * 0.6 + accent.r * 0.4,
		BORDER.g * 0.6 + accent.g * 0.4,
		BORDER.b * 0.6 + accent.b * 0.4, 1.0)

## 资源加载容错：文件不存在返回 null，调用方退化为文字占位。
static func safe_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	return res as Texture2D
