class_name Tower
extends Node2D

@export var tower_type: String = ""
@export var damage: int = 0
@export var range: float = 0.0
@export var fire_rate: float = 0.0
@export var level: int = 1

var map_pos: Vector2 = Vector2.ZERO
var cooldown: float = 0.0
var invested: int = 0
var kind: String = "single"
var splash: float = 0.0
var slow: float = 0.0
var slow_time: float = 0.0
var color: Color = Color("#f2c14e")
