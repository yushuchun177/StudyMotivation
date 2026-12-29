class_name TowerDefenseManager
extends Node

signal wave_changed(wave: int)
signal resource_changed(gold: int, lives: int)
signal game_over_signal(victory: bool)
signal tower_changed()

var wave: int = 0
var lives: int = 20
var max_lives: int = 20
var gold: int = 240
var towers: Array[Tower] = []
var enemies: Array[Enemy] = []
var path_points: PackedVector2Array = PackedVector2Array()
var build_spots: Array[Vector2] = []

var tower_configs: Dictionary = {}
var enemy_configs: Dictionary = {}
var wave_table: Array = []
var path: TDPath = TDPath.new()

var spawn_queue: Array[Dictionary] = []
var spawn_timer: float = 0.0
var wave_active: bool = false
var wave_timer: float = 8.0
var finished: bool = false
var victory: bool = false
var game_speed: float = 1.0
var paused: bool = false
var projectiles: Array[Dictionary] = []
var selected_tower: Tower = null
var pending_build_type: String = "arrow"
var message: String = ""

func load_level(level: Dictionary) -> void:
	wave = 0
	max_lives = int(level.get("lives", 20))
	lives = max_lives
	gold = int(level.get("gold", 240))
	towers = []
	enemies = []
	projectiles = []
	spawn_queue = []
	wave_active = false
	wave_timer = 8.0
	finished = false
	victory = false
	paused = false
	selected_tower = null
	path_points = PackedVector2Array()
	for p in level.get("path", []):
		if p is Array and p.size() >= 2:
			path_points.append(Vector2(float(p[0]), float(p[1])))
	path.setup(path_points)
	build_spots = []
	for p in level.get("spots", []):
		if p is Array and p.size() >= 2:
			build_spots.append(Vector2(float(p[0]), float(p[1])))
	tower_configs = level.get("towers", {})
	enemy_configs = level.get("enemy_types", {})
	wave_table = level.get("wave_table", [])
	message = "准备布防"
	resource_changed.emit(gold, lives)
	wave_changed.emit(wave)

func start_wave() -> void:
	if finished or wave_active or wave >= wave_table.size():
		return
	var spec: Dictionary = wave_table[wave]
	spawn_queue = []
	for group in spec.get("groups", []):
		var etype: String = str(group.get("type", "grunt"))
		var count: int = int(group.get("count", 1))
		var gap: float = float(group.get("gap", 0.8))
		for i in range(count):
			spawn_queue.append({"type": etype, "gap": gap})
	wave += 1
	wave_active = true
	spawn_timer = 0.1
	message = "第 %d 波来袭" % wave
	wave_changed.emit(wave)

func _process(delta: float) -> void:
	if finished or paused:
		return
	var dt: float = delta * game_speed
	if wave_active:
		spawn_timer -= dt
		if spawn_timer <= 0.0 and not spawn_queue.is_empty():
			var entry: Dictionary = spawn_queue.pop_front()
			spawn_enemy(str(entry["type"]))
			spawn_timer = float(entry["gap"])
		if spawn_queue.is_empty() and enemies.is_empty():
			wave_active = false
			if wave >= wave_table.size():
				_finish(true)
			else:
				wave_timer = 6.0
				message = "第 %d 波清空，金币 +%d" % [wave, 20 + wave * 5]
				gold += 20 + wave * 5
				resource_changed.emit(gold, lives)
	else:
		wave_timer -= dt
		if wave_timer <= 0.0:
			start_wave()

	# 敌人沿路径移动
	for i in range(enemies.size() - 1, -1, -1):
		var e: Enemy = enemies[i]
		if e.dead:
			enemies.remove_at(i)
			continue
		if e.slow_timer > 0.0:
			e.slow_timer -= dt
			if e.slow_timer <= 0.0:
				e.slow_factor = 1.0
		e.progress += e.speed * e.slow_factor * dt
		e.map_pos = path.get_position_at(e.progress)
		if e.progress >= path.get_length() - 1.0:
			enemies.remove_at(i)
			e.dead = true
			lives = maxi(0, lives - 1)
			resource_changed.emit(gold, lives)
			message = "漏怪！核心生命 -1"
			if lives <= 0:
				_finish(false)

	# 塔自动索敌开火
	for t in towers:
		t.cooldown -= dt
		if t.cooldown > 0.0:
			continue
		var target: Enemy = _find_target(t)
		if target != null:
			projectiles.append({
				"pos": t.map_pos, "target": target, "tower": t,
				"speed": 420.0, "damage": t.damage, "kind": t.kind,
				"splash": t.splash, "slow": t.slow, "slow_time": t.slow_time,
				"color": t.color
			})
			t.cooldown = 1.0 / maxf(0.1, t.fire_rate)

	# 投射物飞行与命中
	for i in range(projectiles.size() - 1, -1, -1):
		var p: Dictionary = projectiles[i]
		var tgt: Enemy = p["target"] as Enemy
		if tgt == null or tgt.dead:
			projectiles.remove_at(i)
			continue
		var diff: Vector2 = tgt.map_pos - (p["pos"] as Vector2)
		var step: float = float(p["speed"]) * dt
		if diff.length() <= step + 6.0:
			_apply_hit(p, tgt)
			projectiles.remove_at(i)
		else:
			p["pos"] = (p["pos"] as Vector2) + diff.normalized() * step

func _find_target(t: Tower) -> Enemy:
	var best: Enemy = null
	var best_progress: float = -1.0
	for e in enemies:
		if e.dead:
			continue
		if t.map_pos.distance_to(e.map_pos) <= t.range and e.progress > best_progress:
			best = e
			best_progress = e.progress
	return best

func _apply_hit(p: Dictionary, target: Enemy) -> void:
	var kind: String = str(p["kind"])
	var dmg: int = int(p["damage"])
	if kind == "splash":
		var radius: float = float(p["splash"])
		for e in enemies:
			if not e.dead and e.map_pos.distance_to(target.map_pos) <= radius:
				_damage_enemy(e, dmg if e == target else int(round(float(dmg) * 0.8)))
	elif kind == "slow":
		_damage_enemy(target, dmg)
		target.slow_factor = minf(target.slow_factor, float(p["slow"]))
		target.slow_time = maxf(target.slow_time, float(p["slow_time"]))
	else:
		_damage_enemy(target, dmg)

func _damage_enemy(e: Enemy, raw: int) -> void:
	var amount: int = maxi(1, raw - e.armor)
	e.hp -= amount
	if e.hp <= 0 and not e.dead:
		e.dead = true
		gold += e.reward
		DataManager.add_points("td", 1)
		message = "击杀 %s，+%d 金币" % [e.enemy_type, e.reward]
		resource_changed.emit(gold, lives)

func spawn_enemy(enemy_type: String = "grunt") -> Enemy:
	var cfg: Dictionary = enemy_configs.get(enemy_type, {})
	var scale: float = 1.0 + 0.12 * float(maxi(0, wave - 1))
	var e: Enemy = Enemy.new()
	e.enemy_type = enemy_type
	e.max_hp = int(round(float(cfg.get("hp", 60)) * scale))
	e.hp = e.max_hp
	e.speed = float(cfg.get("speed", 65.0))
	e.armor = int(cfg.get("armor", 0))
	e.reward = int(cfg.get("reward", 12))
	e.color = Color.from_string(str(cfg.get("color", "#d96b6b")), Color("#d96b6b"))
	e.progress = 0.0
	e.map_pos = path.get_position_at(0.0)
	enemies.append(e)
	return e

func place_tower(tower_type: String, position: Vector2) -> bool:
	if finished:
		return false
	var cfg: Dictionary = tower_configs.get(tower_type, {})
	if cfg.is_empty():
		return false
	var cost: int = int(cfg.get("cost", 0))
	if gold < cost or not is_valid_build_pos(position):
		if gold < cost:
			message = "金币不足，需要 %d" % cost
		else:
			message = "只能在建造点或空地建造"
		return false
	var t: Tower = Tower.new()
	t.tower_type = tower_type
	t.damage = int(cfg.get("damage", 10))
	t.range = float(cfg.get("range", 130.0))
	t.fire_rate = float(cfg.get("fire_rate", 1.0))
	t.kind = str(cfg.get("kind", "single"))
	t.splash = float(cfg.get("splash", 0.0))
	t.slow = float(cfg.get("slow", 1.0))
	t.slow_time = float(cfg.get("slow_time", 0.0))
	t.color = Color.from_string(str(cfg.get("color", "#f2c14e")), Color("#f2c14e"))
	t.map_pos = position
	t.invested = cost
	gold -= cost
	towers.append(t)
	selected_tower = t
	message = "建造 %s，-%d 金币" % [str(cfg.get("name", tower_type)), cost]
	resource_changed.emit(gold, lives)
	tower_changed.emit()
	return true

func is_valid_build_pos(pos: Vector2) -> bool:
	for spot in build_spots:
		if spot.distance_to(pos) <= 36.0:
			return true
	return false

func find_tower_at(pos: Vector2) -> Tower:
	for t in towers:
		if t.map_pos.distance_to(pos) <= 24.0:
			return t
	return null

func upgrade_selected() -> bool:
	var t: Tower = selected_tower
	if t == null or t.level >= 3:
		return false
	var cost: int = int(round(float(t.invested) * (0.8 if t.level == 1 else 1.2)))
	if gold < cost:
		message = "升级金币不足"
		return false
	gold -= cost
	t.damage = int(round(float(t.damage) * 1.45))
	t.range *= 1.12
	t.fire_rate *= 1.12
	t.invested += cost
	t.level += 1
	message = "塔升至 Lv.%d" % t.level
	resource_changed.emit(gold, lives)
	tower_changed.emit()
	return true

func sell_selected() -> bool:
	var t: Tower = selected_tower
	if t == null:
		return false
	var refund: int = int(round(float(t.invested) * 0.7))
	gold += refund
	towers.erase(t)
	selected_tower = null
	message = "出售塔，+%d 金币" % refund
	resource_changed.emit(gold, lives)
	tower_changed.emit()
	return true

func _finish(is_victory: bool) -> void:
	finished = true
	victory = is_victory
	paused = true
	if is_victory:
		DataManager.add_points("td", 50)
	message = "胜利！" if is_victory else "核心失守"
	game_over_signal.emit(is_victory)
