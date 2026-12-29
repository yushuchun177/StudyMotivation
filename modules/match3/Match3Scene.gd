extends Control

@onready var manager: Match3Manager = $Match3Manager
@onready var board: Match3Board = $Board
@onready var ui: Match3UI = $Match3UI
@onready var status_label: Label = $StatusLabel
@onready var back_button: Button = $Header/BackButton

var _level: Dictionary = {}

func _ready() -> void:
	UIStyle.style_button(back_button, UIStyle.CYAN, 56.0)
	back_button.pressed.connect(func() -> void: GameManager.change_screen("lobby"))
	ui.restart_button.pressed.connect(_restart)
	board.setup(manager)
	board.cell_selected.connect(_on_cell_selected)
	manager.board_changed.connect(func() -> void: board.queue_redraw())
	manager.score_changed.connect(func(_s: int) -> void: _refresh_labels())
	manager.moves_changed.connect(func(_m: int) -> void: _refresh_labels())
	manager.game_ended.connect(func(victory: bool, score: int) -> void:
		_refresh_labels()
		status_label.text = manager.last_message
		UIManager.show_popup("对局结束", "%s
得分 %d / 目标 %d
消消乐积分：%d" % [
			"达成目标！奖励 +50 积分" if victory else "步数用尽",
			score, manager.goal, DataManager.get_points("match3")
		])
	)
	var levels: Array[Dictionary] = DataManager.get_match3_levels()
	_level = levels[0] if not levels.is_empty() else {}
	_restart()

func _restart() -> void:
	board.first_cell = Vector2i(-1, -1)
	manager.init_board(_level)
	board.cell_size = Vector2(576.0 / float(manager.width), 768.0 / float(manager.height))
	board.queue_redraw()
	_refresh_labels()
	status_label.text = manager.last_message

func _refresh_labels() -> void:
	ui.update_labels(manager.score, manager.moves, manager.goal)

func _on_cell_selected(cell: Vector2i) -> void:
	if manager.finished or cell.x < 0 or cell.y < 0 or cell.x >= manager.width or cell.y >= manager.height:
		return
	if board.first_cell == Vector2i(-1, -1):
		board.first_cell = cell
		status_label.text = "已选 (%d,%d)，请选择相邻格" % [cell.x, cell.y]
		board.queue_redraw()
		return
	var prev: Vector2i = board.first_cell
	board.first_cell = Vector2i(-1, -1)
	if manager.swap_gems(prev.x, prev.y, cell.x, cell.y):
		status_label.text = manager.last_message
	else:
		status_label.text = manager.last_message
	_refresh_labels()
	board.queue_redraw()
