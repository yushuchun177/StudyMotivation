class_name ButtonBase
extends Button

signal action_triggered(action_name: String)

@export var action_name: String = ""

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	action_triggered.emit(action_name)
