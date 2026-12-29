class_name DressUpManager
extends Node

signal outfit_changed(outfit: Dictionary)

var costumes: Dictionary = {}

func load_costumes() -> void:
	costumes = DataManager.get_costumes()

func get_categories() -> Array[String]:
	return CostumeData.CATEGORIES.duplicate()

func get_costumes_by_category(category: String) -> Array[CostumeData]:
	var out: Array[CostumeData] = []
	for id in costumes.keys():
		var c: CostumeData = costumes[id] as CostumeData
		if c != null and c.category == category:
			out.append(c)
	return out

func equip_costume(costume_id: String) -> bool:
	var c: CostumeData = costumes.get(costume_id, null) as CostumeData
	if c == null or not DataManager.is_costume_unlocked(costume_id):
		return false
	var ok: bool = DataManager.equip_costume(costume_id, c.category)
	if ok:
		outfit_changed.emit(get_current_outfit())
	return ok

func unequip_costume(category: String) -> void:
	DataManager.unequip_costume(category)
	outfit_changed.emit(get_current_outfit())

func get_current_outfit() -> Dictionary:
	return DataManager.get_equipped()

func save_outfit() -> void:
	DataManager.notify_changed()
