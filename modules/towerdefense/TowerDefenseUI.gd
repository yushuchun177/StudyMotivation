class_name TowerDefenseUI
extends VBoxContainer

@onready var gold_label: Label = $GoldLabel
@onready var lives_label: Label = $LivesLabel
@onready var wave_label: Label = $WaveLabel
@onready var start_wave_button: Button = $StartWaveButton
@onready var build_bar: HBoxContainer = $BuildBar
@onready var action_bar: HBoxContainer = $ActionBar
@onready var upgrade_button: Button = $ActionBar/UpgradeButton
@onready var sell_button: Button = $ActionBar/SellButton

func _ready() -> void:
	UIStyle.style_button(start_wave_button, UIStyle.ACCENT, 68.0)
	for c in build_bar.get_children():
		if c is Button:
			UIStyle.style_button(c as Button, UIStyle.PANEL_HI, 60.0)
	UIStyle.style_button(upgrade_button, UIStyle.GREEN, 56.0)
	UIStyle.style_button(sell_button, UIStyle.RED, 56.0)

func update_labels(wave: int, lives: int, gold: int, total_waves: int) -> void:
	wave_label.text = "波次：%d / %d" % [wave, total_waves]
	lives_label.text = "生命：%d" % lives
	gold_label.text = "金币：%d" % gold
