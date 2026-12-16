extends Node2D


@onready var bg = $Background
@onready var fish_container = $Fish
@onready var placer = $Placer
@onready var hud = $Hud
@onready var water = $ReferenceRect

const FISH = preload("res://scenes/fish.tscn")

func _ready() -> void:
	hud.start_placing.connect(placer.start_placing)
	placer.placed.connect(on_item_placed)


func on_item_placed(data, pos):
	if not Currency.coins < data.price:
		var new_fish = FISH.instantiate()
		new_fish.data = data
		new_fish.position = pos
		new_fish.water = Rect2(water.position, water.size)
		fish_container.add_child(new_fish)
		Currency.spend_coins(data.price)
