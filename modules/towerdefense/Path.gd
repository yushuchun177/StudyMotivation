class_name TDPath
extends Node2D
## 折线路径工具：按像素进度插值坐标。

var points: PackedVector2Array = PackedVector2Array()
var segment_lengths: Array[float] = []
var total_length: float = 0.0

func setup(pts: PackedVector2Array) -> void:
	points = pts
	segment_lengths = []
	total_length = 0.0
	for i in range(points.size() - 1):
		var len: float = points[i].distance_to(points[i + 1])
		segment_lengths.append(len)
		total_length += len

func get_length() -> float:
	return total_length

func get_position_at(progress: float) -> Vector2:
	if points.is_empty():
		return Vector2.ZERO
	if points.size() == 1 or total_length <= 0.0:
		return points[0]
	var left: float = clampf(progress, 0.0, total_length)
	for i in range(segment_lengths.size()):
		var seg: float = segment_lengths[i]
		if left <= seg:
			var t: float = 0.0 if seg <= 0.0 else left / seg
			return points[i].lerp(points[i + 1], t)
		left -= seg
	return points[points.size() - 1]

func draw_path(canvas: CanvasItem) -> void:
	for i in range(points.size() - 1):
		canvas.draw_line(points[i], points[i + 1], Color("#2b3b58"), 46.0, true)
		canvas.draw_line(points[i], points[i + 1], Color("#3b5178"), 2.0, true)
