class_name CostumeData
extends Resource

const CATEGORIES: Array[String] = ["发型", "上衣", "下装", "鞋子", "配饰"]
const RARITIES: Array[String] = ["N", "R", "SR", "SSR"]

@export var costume_id: String = ""
@export var name: String = ""
@export var category: String = ""
@export var rarity: String = "N"
@export var pool_id: String = ""
@export var unlock_cost: int = 0
@export var is_limited: bool = false
@export var icon_path: String = ""
@export var model_path: String = ""
@export var description: String = ""
@export var placeholder_color: Color = Color("#5ec8d8")

static func from_dict(data: Dictionary) -> CostumeData:
	var c: CostumeData = CostumeData.new()
	c.costume_id = str(data.get("costume_id", ""))
	c.name = str(data.get("name", ""))
	c.category = str(data.get("category", ""))
	c.rarity = str(data.get("rarity", "N"))
	c.pool_id = str(data.get("pool_id", ""))
	c.unlock_cost = int(data.get("unlock_cost", 0))
	c.is_limited = bool(data.get("is_limited", false))
	c.icon_path = str(data.get("icon_path", ""))
	c.model_path = str(data.get("model_path", ""))
	c.description = str(data.get("description", ""))
	c.placeholder_color = _parse_color(str(data.get("placeholder_color", "#5ec8d8")))
	return c

static func _parse_color(hex: String) -> Color:
	if hex.begins_with("#") and (hex.length() == 7 or hex.length() == 9):
		return Color.from_string(hex, Color("#5ec8d8"))
	return Color("#5ec8d8")
