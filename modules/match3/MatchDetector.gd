class_name MatchDetector
extends RefCounted
## 三消/四消/五消检测。返回匹配组：[{"cells": Array[Vector2i], "gem_type": int, "length": int}]

static func detect(board: Array, width: int, height: int) -> Array[Dictionary]:
	var groups: Array[Dictionary] = []
	# 横向扫描
	for y in range(height):
		var x: int = 0
		while x < width:
			var gem: Gem = _at(board, x, y)
			if gem == null:
				x += 1
				continue
			var end: int = x + 1
			while end < width:
				var next_gem: Gem = _at(board, end, y)
				if next_gem == null or next_gem.gem_type != gem.gem_type:
					break
				end += 1
			if end - x >= 3:
				var cells: Array[Vector2i] = []
				for cx in range(x, end):
					cells.append(Vector2i(cx, y))
				groups.append({"cells": cells, "gem_type": gem.gem_type, "length": end - x})
			x = end
	# 纵向扫描
	for x in range(width):
		var y: int = 0
		while y < height:
			var gem: Gem = _at(board, x, y)
			if gem == null:
				y += 1
				continue
			var end: int = y + 1
			while end < height:
				var next_gem: Gem = _at(board, x, end)
				if next_gem == null or next_gem.gem_type != gem.gem_type:
					break
				end += 1
			if end - y >= 3:
				var cells: Array[Vector2i] = []
				for cy in range(y, end):
					cells.append(Vector2i(x, cy))
				groups.append({"cells": cells, "gem_type": gem.gem_type, "length": end - y})
			y = end
	return _merge_overlapping(groups)

static func has_possible_move(board: Array, width: int, height: int) -> bool:
	for y in range(height):
		for x in range(width):
			for offset in [Vector2i(1, 0), Vector2i(0, 1)]:
				var nx: int = x + offset.x
				var ny: int = y + offset.y
				if nx >= width or ny >= height:
					continue
				var a: Gem = _at(board, x, y)
				var b: Gem = _at(board, nx, ny)
				if a == null or b == null or a.gem_type == b.gem_type:
					continue
				_swap_temp(board, x, y, nx, ny)
				var found: bool = not detect(board, width, height).is_empty()
				_swap_temp(board, x, y, nx, ny)
				if found:
					return true
	return false

static func _swap_temp(board: Array, x1: int, y1: int, x2: int, y2: int) -> void:
	var a: Gem = _at(board, x1, y1)
	var b: Gem = _at(board, x2, y2)
	if a == null or b == null:
		return
	var t: int = a.gem_type
	a.gem_type = b.gem_type
	b.gem_type = t

static func _at(board: Array, x: int, y: int) -> Gem:
	if y < 0 or y >= board.size():
		return null
	var row: Variant = board[y]
	if not (row is Array) or x < 0 or x >= (row as Array).size():
		return null
	return (row as Array)[x] as Gem

static func _merge_overlapping(groups: Array[Dictionary]) -> Array[Dictionary]:
	var merged: Array[Dictionary] = []
	for g in groups:
		var cells: Array[Vector2i] = g["cells"]
		var idx: int = -1
		for i in range(merged.size()):
			var existing: Array[Vector2i] = merged[i]["cells"]
			for c in cells:
				if existing.has(c):
					idx = i
					break
			if idx >= 0:
				break
		if idx < 0:
			var copy: Dictionary = {"cells": cells.duplicate(), "gem_type": int(g["gem_type"]), "length": int(g["length"])}
			merged.append(copy)
		else:
			var target: Array[Vector2i] = merged[idx]["cells"]
			for c in cells:
				if not target.has(c):
					target.append(c)
			merged[idx]["length"] = target.size()
	return merged
