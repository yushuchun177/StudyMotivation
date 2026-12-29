class_name Gem
extends RefCounted

var gem_type: int = 0
var x: int = 0
var y: int = 0
var matched: bool = false
var selected: bool = false

func _init(t: int = 0, gx: int = 0, gy: int = 0) -> void:
	gem_type = t
	x = gx
	y = gy
