class_name Match3UI
extends VBoxContainer

@onready var score_label: Label = $ScoreLabel
@onready var moves_label: Label = $MovesLabel
@onready var goal_label: Label = $GoalLabel
@onready var restart_button: Button = $RestartButton

func _ready() -> void:
	UIStyle.style_button(restart_button, UIStyle.RED, 68.0)

func update_labels(score: int, moves: int, goal: int) -> void:
	score_label.text = "分数：%d / %d" % [score, goal]
	moves_label.text = "剩余步数：%d" % moves
	goal_label.text = "目标：%d" % goal
