class_name StudyUI
extends VBoxContainer

@onready var grade_bar: HBoxContainer = $GradeBar
@onready var score_label: Label = $ScoreLabel
@onready var points_label: Label = $PointsLabel
@onready var wrong_label: Label = $WrongLabel
@onready var next_button: Button = $NextButton

var manager: StudyManager

func setup(mgr: StudyManager) -> void:
	manager = mgr
	UIStyle.style_button(next_button, UIStyle.CYAN, 68.0)
	var names: Dictionary = {1: "一年级上", 2: "二年级上", 3: "三年级上", 4: "四年级上", 5: "五年级上"}
	for g in [1, 2, 3, 4, 5]:
		var b: Button = Button.new()
		b.text = str(names[g])
		b.custom_minimum_size = Vector2(0, 56)
		UIStyle.style_button(b, UIStyle.PURPLE, 56.0)
		var grade_val: int = g
		b.pressed.connect(func() -> void: mgr.set_grade(grade_val))
		grade_bar.add_child(b)

func refresh(score: int) -> void:
	score_label.text = "本次得分：%d" % score
	points_label.text = "学习积分：%d" % DataManager.get_points("study")
	wrong_label.text = "错题记录：%d 题" % (manager.get_wrong_count() if manager != null else 0)
