class_name Enemy
extends Node2D

@export var enemy_type: String = ""
@export var hp: int = 0
@export var max_hp: int = 0
@export var speed: float = 0.0
@export var reward: int = 0

var armor: int = 0
var progress: float = 0.0
var slow_factor: float = 1.0
var slow_timer: float = 0.0
var dead: bool = false
var color: Color = Color("#d96b6b")
var map_pos: Vector2 = Vector2.ZERO
var radius: float = 11.0
