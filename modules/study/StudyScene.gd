extends Control

@onready var manager: StudyManager = $StudyManager
@onready var question_view: QuestionView = $QuestionView
@onready var study_ui: StudyUI = $StudyUI
@onready var status_label: Label = $StatusLabel
@onready var back_button: Button = $Header/BackButton

func _ready() -> void:
	UIStyle.style_button(back_button, UIStyle.CYAN, 56.0)
	back_button.pressed.connect(func() -> void: GameManager.change_screen("lobby"))
	study_ui.setup(manager)
	question_view.submit_button.pressed.connect(func() -> void:
		var result: Dictionary = manager.submit_answer(question_view.selected_index)
		if not bool(result.get("valid", false)):
			question_view.feedback_label.text = "请先选择一个选项"
			return
		var correct: bool = bool(result["correct"])
		question_view.feedback_label.text = "回答正确，+%d 学习积分" % int(result["points_awarded"]) if correct else "回答错误，正确答案：第 %d 项" % (int(result["expected"]) + 1)
		study_ui.refresh(manager.get_score())
		status_label.text = "已自动保存到本地存档"
	)
	study_ui.next_button.pressed.connect(func() -> void:
		manager.next_question()
		study_ui.refresh(manager.get_score())
	)
	manager.question_changed.connect(func(_data: QuestionData) -> void:
		question_view.show_question(manager.current_question())
		status_label.text = "%d 年级上册 · 第 %d/%d 题" % [manager.grade, manager.current_index + 1, manager.questions.size()]
	)
	manager.grade_changed.connect(func(g: int) -> void:
		study_ui.refresh(manager.get_score())
		status_label.text = "已切换到 %d 年级上册" % g
	)
	manager.load_questions()
	study_ui.refresh(manager.get_score())
