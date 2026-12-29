class_name TowerField
extends Control

var manager: TowerDefenseManager

func setup(mgr: TowerDefenseManager) -> void:
	manager = mgr
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
	if manager == null:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var existing: Tower = manager.find_tower_at(mb.position)
			if existing != null:
				manager.selected_tower = existing
				manager.message = "已选中塔，可升级或出售"
				manager.tower_changed.emit()
			else:
				manager.selected_tower = null
				manager.place_tower(manager.pending_build_type, mb.position)
			queue_redraw()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
			manager.selected_tower = null
			manager.tower_changed.emit()
			queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), Color("#121a29"))
	if manager == null:
		return
	manager.path.draw_path(self)
	# 入口与核心
	if not manager.path_points.is_empty():
		draw_circle(manager.path_points[0], 16.0, UIStyle.RED)
		var core: Vector2 = manager.path_points[manager.path_points.size() - 1]
		draw_circle(core, 24.0, UIStyle.CYAN)
		draw_circle(core, 11.0, UIStyle.ACCENT)
	# 建造点
	for spot in manager.build_spots:
		draw_circle(spot, 17.0, Color("#1d2b42"))
		draw_arc(spot, 17.0, 0.0, TAU, 20, UIStyle.BORDER, 1.5, true)
		draw_line(spot + Vector2(-5, 0), spot + Vector2(5, 0), UIStyle.MUTED, 1.5)
		draw_line(spot + Vector2(0, -5), spot + Vector2(0, 5), UIStyle.MUTED, 1.5)
	# 塔
	for t in manager.towers:
		if t == manager.selected_tower:
			draw_arc(t.map_pos, t.range, 0.0, TAU, 40, Color(1, 1, 1, 0.35), 1.5, true)
		draw_circle(t.map_pos, 16.0, Color("#172033"))
		draw_arc(t.map_pos, 16.0, 0.0, TAU, 20, t.color, 2.0, true)
		draw_circle(t.map_pos, 8.0, t.color)
		for i in range(t.level):
			draw_circle(t.map_pos + Vector2(-6.0 + float(i) * 6.0, 22.0), 2.5, UIStyle.ACCENT)
	# 敌人
	for e in manager.enemies:
		draw_circle(e.map_pos, e.radius, e.color if e.slow_timer <= 0.0 else UIStyle.CYAN)
		var w: float = e.radius * 2.0
		var y: float = e.map_pos.y - e.radius - 8.0
		draw_rect(Rect2(e.map_pos.x - w * 0.5, y, w, 4.0), Color("#0b101a"))
		draw_rect(Rect2(e.map_pos.x - w * 0.5, y, w * clampf(float(e.hp) / float(maxi(1, e.max_hp)), 0.0, 1.0), 4.0), UIStyle.GREEN)
	# 投射物
	for p in manager.projectiles:
		draw_circle(p["pos"] as Vector2, 4.0, p["color"] as Color)
