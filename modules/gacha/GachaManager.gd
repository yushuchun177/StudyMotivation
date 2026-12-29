class_name GachaManager
extends Node

signal draw_completed(results: Array[Dictionary])
signal draw_failed(reason: String)

const DUPLICATE_REFUND: int = 20

var pools: Dictionary = {}
var current_pool_id: String = ""

func load_pools() -> void:
	pools = DataManager.get_gacha_pools()
	if not pools.has(current_pool_id) and not pools.is_empty():
		current_pool_id = str(pools.keys()[0])

func select_pool(pool_id: String) -> bool:
	if not pools.has(pool_id):
		return false
	current_pool_id = pool_id
	return true

func get_current_pool() -> GachaPoolData:
	return pools.get(current_pool_id, null) as GachaPoolData

func can_afford(cost: int) -> bool:
	return cost > 0 and DataManager.get_player_data().gacha_points >= cost

func draw_single() -> Array[Dictionary]:
	return _execute_draw(1)

func draw_ten() -> Array[Dictionary]:
	return _execute_draw(10)

func obtain_costume(costume_id: String) -> bool:
	return DataManager.unlock_costume(costume_id)

func _execute_draw(times: int) -> Array[Dictionary]:
	var pool: GachaPoolData = get_current_pool()
	if pool == null or not pool.is_available():
		draw_failed.emit("卡池不可用")
		return []
	var cost: int = pool.cost_single if times == 1 else pool.cost_ten
	var results: Array[Dictionary] = []
	# 1. 先校验积分
	if not can_afford(cost):
		draw_failed.emit("抽卡积分不足，需要 %d" % cost)
		return []
	var by_rarity: Dictionary = _classify_costumes(pool)
	if by_rarity.is_empty():
		draw_failed.emit("卡池未配置服装")
		return []
	# 事务草稿：任一步失败直接丢弃，真实玩家数据不被改动
	var draft: PlayerData = PlayerData.new()
	draft.restore(DataManager.get_player_data().to_dict())
	# 2. 扣除积分
	if not draft.spend_gacha_points(cost):
		draw_failed.emit("积分扣除失败")
		return []
	var pity: int = draft.get_pity(pool.pool_id)
	for i in range(times):
		var force_high: bool = (pity + 1) >= pool.pity_threshold
		var rarity: String = GachaPool.roll_rarity(pool.rates, force_high)
		var cid: String = GachaPool.pick_costume(rarity, by_rarity, pool.costume_ids)
		var c: CostumeData = DataManager.get_costume(cid)
		if c == null:
			draw_failed.emit("服装配置缺失：" + cid)
			return []
		# 3. 写入解锁与重复处理
		var is_new: bool = draft.unlock_costume(cid)
		var refund: int = 0
		if not is_new:
			refund = DUPLICATE_REFUND
			if not draft.add_gacha_points(refund):
				return []
		if c.rarity == "SR" or c.rarity == "SSR":
			pity = 0
		else:
			pity += 1
		results.append({
			"costume_id": cid, "name": c.name, "rarity": c.rarity,
			"is_new": is_new, "refund": refund
		})
	draft.set_pity(pool.pool_id, pity)
	draft.record_gacha({
		"pool_id": pool.pool_id,
		"results": results.duplicate(true),
		"time": int(Time.get_unix_time_from_system())
	})
	# 原子提交并触发自动存档
	DataManager.get_player_data().restore(draft.to_dict())
	DataManager.notify_changed()
	draw_completed.emit(results)
	return results

func _classify_costumes(pool: GachaPoolData) -> Dictionary:
	var out: Dictionary = {}
	for cid in pool.costume_ids:
		var c: CostumeData = DataManager.get_costume(cid)
		if c == null:
			continue
		if not out.has(c.rarity):
			out[c.rarity] = []
		(out[c.rarity] as Array).append(cid)
	return out
