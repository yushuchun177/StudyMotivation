class_name GachaResultDisplay
extends Control

func show_result(results: Array[Dictionary]) -> void:
	var lines: Array[String] = []
	for item in results:
		var tag: String = "新获得" if bool(item.get("is_new", false)) else "重复返还 %d 积分" % int(item.get("refund", 0))
		lines.append("[%s] %s · %s" % [str(item.get("rarity", "N")), str(item.get("name", "")), tag])
	UIManager.show_popup("抽卡结果", "\n".join(lines))

func clear() -> void:
	visible = false
