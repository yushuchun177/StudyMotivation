class_name QuestionView
extends VBoxContainer

@onready var prompt_label: Label = $PromptLabel
@onready var latex_label: RichTextLabel = $LatexLabel
@onready var options_box: VBoxContainer = $OptionsBox
@onready var submit_button: Button = $SubmitButton
@onready var feedback_label: Label = $FeedbackLabel

var selected_index: int = -1

func _ready() -> void:
	latex_label.bbcode_enabled = true
	latex_label.fit_content = true
	UIStyle.style_button(submit_button, UIStyle.GREEN, 72.0)
	prompt_label.add_theme_font_size_override("font_size", 24)
	prompt_label.add_theme_color_override("font_color", UIStyle.TEXT)
	feedback_label.add_theme_color_override("font_color", UIStyle.CYAN)

func show_question(data: QuestionData) -> void:
	selected_index = -1
	prompt_label.text = data.prompt
	latex_label.text = LatexRenderer.render(data.latex)
	feedback_label.text = ""
	for c in options_box.get_children():
		c.queue_free()
	for i in range(data.options.size()):
		var b: Button = Button.new()
		b.text = "%d. %s" % [i + 1, LatexRenderer.to_plain(data.options[i])]
		UIStyle.style_button(b, UIStyle.PANEL_HI, 64.0)
		var idx: int = i
		b.pressed.connect(func() -> void:
			selected_index = idx
			for child in options_box.get_children():
				if child is Button:
					UIStyle.style_button(child as Button, UIStyle.PANEL_HI, 64.0)
			UIStyle.style_button(b, UIStyle.ACCENT, 64.0)
			feedback_label.text = "已选择第 %d 项，点击提交" % (idx + 1)
		)
		options_box.add_child(b)

func clear() -> void:
	prompt_label.text = ""
	latex_label.text = ""
	feedback_label.text = ""
	for c in options_box.get_children():
		c.queue_free()
