class_name Match3Manager
extends Node

signal score_changed(score: int)
signal moves_changed(moves: int)
signal board_changed()
signal game_ended(victory: bool, score: int)

const BASE_SCORE: Dictionary = {3: 60, 4: 160, 5: 300}

var width: int = 6
var height: int = 8
var gem_types: int = 5
var moves: int = 20
var score: int = 0
var goal: int = 1000
var board: Array = []
var combo: int = 0
var finished: bool = false
var last_message: String = ""

func init_board(level: Dictionary = {}) -> void:
	width = maxi(3, int(level.get("width", 6)))
	height = maxi(3, int(level.get("height", 8)))
	gem_types = maxi(3, int(level.get("gem_types", 5)))
	moves = maxi(1, int(level.get("moves", 20)))
	goal = maxi(1, int(level.get("goal", 1000)))
	score = 0
	combo = 0
	finished = false
	last_message = "棋盘已就绪"
	board = []
	for y in range(height):
		var row: Array[Gem] = []
		for x in range(width):
			row.append(null)
		board.append(row)
		for x in range(width):
			row[x] = Gem.new(_safe_type(x, y), x, y)
	score_changed.emit(score)
	moves_changed.emit(moves)
	board_changed.emit()

func _safe_type(x: int, y: int) -> int:
	var banned: Dictionary = {}
	if x >= 2:
		var a: Gem = _at(x - 1, y)
		var b: Gem = _at(x - 2, y)
		if a != null and b != null and a.gem_type == b.gem_type:
			banned[a.gem_type] = true
	if y >= 2:
		var a: Gem = _at(x, y - 1)
		var b: Gem = _at(x, y - 2)
		if a != null and b != null and a.gem_type == b.gem_type:
			banned[a.gem_type] = true
	var candidates: Array[int] = []
	for t in range(gem_types):
		if not banned.has(t):
			candidates.append(t)
	if candidates.is_empty():
		return randi() % gem_types
	return candidates[randi() % candidates.size()]

func swap_gems(x1: int, y1: int, x2: int, y2: int) -> bool:
	if finished or moves <= 0:
		return false
	if not _adjacent(x1, y1, x2, y2) or _at(x1, y1) == null or _at(x2, y2) == null:
		return false
	_swap_cells(x1, y1, x2, y2)
	var groups: Array[Dictionary] = MatchDetector.detect(board, width, height)
	if groups.is_empty():
		_swap_cells(x1, y1, x2, y2)
		last_message = "没有形成三消，已还原"
		return false
	moves -= 1
	moves_changed.emit(moves)
	combo = 0
	_resolve_loop(groups)
	return true

func _resolve_loop(initial: Array[Dictionary]) -> void:
	var groups: Array[Dictionary] = initial
	while not groups.is_empty() and not finished:
		combo += 1
		var multiplier: float = 1.0 + 0.5 * float(combo - 1)
		var gained: int = 0
		for g in groups:
			var length: int = maxi(3, int(g["length"]))
			var base: int = int(BASE_SCORE.get(length, 300))
			gained += int(round(float(base) * multiplier))
			for cell in g["cells"]:
				var gem: Gem = _at(cell.x, cell.y)
				if gem != null:
					gem.matched = true
		score += gained
		last_message = "消除 %d 组，+%d 分（连击 ×%d）" % [groups.size(), gained, combo]
		score_changed.emit(score)
		board_changed.emit()
		_remove_and_fill()
		groups = MatchDetector.detect(board, width, height)
		if score >= goal:
			end_game(true)
			return
	if moves <= 0 and not finished:
		end_game(false)
		return
	if not MatchDetector.has_possible_move(board, width, height):
		init_board({"width": width, "height": height, "gem_types": gem_types, "moves": moves, "goal": goal})
		last_message = "无可用交换，已重排棋盘"

func _remove_and_fill() -> void:
	for x in range(width):
		var write_y: int = height - 1
		for y in range(height - 1, -1, -1):
			var gem: Gem = _at(x, y)
			if gem != null and not gem.matched:
				if write_y != y:
					var target: Gem = _at(x, write_y)
					if target != null:
						target.gem_type = gem.gem_type
						target.matched = false
				write_y -= 1
		for y in range(write_y, -1, -1):
			var gem: Gem = _at(x, y)
			if gem != null:
				gem.gem_type = randi() % gem_types
				gem.matched = false

func detect_matches() -> Array[Dictionary]:
	return MatchDetector.detect(board, width, height)

func remove_matches() -> void:
	_resolve_loop(detect_matches())

func fill_board() -> void:
	_remove_and_fill()
	board_changed.emit()

func check_goal() -> bool:
	return score >= goal

func end_game(victory: bool) -> void:
	if finished:
		return
	finished = true
	last_message = "胜利！" if victory else "步数用尽"
	if victory:
		DataManager.add_points("match3", 50)
	game_ended.emit(victory, score)

func restart(level: Dictionary = {}) -> void:
	init_board(level)

func _adjacent(x1: int, y1: int, x2: int, y2: int) -> bool:
	return absi(x1 - x2) + absi(y1 - y2) == 1

func _swap_cells(x1: int, y1: int, x2: int, y2: int) -> void:
	var a: Gem = _at(x1, y1)
	var b: Gem = _at(x2, y2)
	if a == null or b == null:
		return
	var t: int = a.gem_type
	a.gem_type = b.gem_type
	b.gem_type = t

func _at(x: int, y: int) -> Gem:
	if y < 0 or y >= board.size():
		return null
	var row: Variant = board[y]
	if not (row is Array) or x < 0 or x >= (row as Array).size():
		return null
	return (row as Array)[x] as Gem
