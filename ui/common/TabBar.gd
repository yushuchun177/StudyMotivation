class_name UITabBar
extends HBoxContainer

signal tab_selected(tab_name: String)

var tabs: Array[String] = []
var current: String = ""

func add_tab(tab_name: String) -> void:
	tabs.append(tab_name)

func select_tab(tab_name: String) -> void:
	if not tabs.has(tab_name):
		return
	current = tab_name
	tab_selected.emit(current)
