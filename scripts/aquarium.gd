extends Node2D


@onready var bg = $Background
@onready var fish_container = $Fish
@onready var food_container = $Food
@onready var coin_container = $Coins
@onready var placer = $Placer
@onready var hud = $Hud
@onready var water = $WaterRect

const FISH = preload("res://scenes/fish.tscn")
const FOOD = preload("res://scenes/pickups/food.tscn")
const COIN = preload("res://scenes/pickups/coin.tscn")

func _ready() -> void:
	hud.start_placing.connect(placer.start_placing)
	placer.placed.connect(on_item_placed)
	


func on_item_placed(data, pos):
	if not Currency.coins < data.price:
		spawn_fish(data, pos)
		Currency.spend_coins(data.price)


## makes one fish of the given species at pos
func spawn_fish(data: FishData, pos: Vector2):
	var new_fish = FISH.instantiate()
	new_fish.data = data
	new_fish.position = pos
	new_fish.water = Rect2(water.position, water.size)
	fish_container.add_child(new_fish)
	new_fish.coin_dropped.connect(on_coin_dropped)
	new_fish.clicked.connect(hud.show_fish_ui)
	new_fish.hovered.connect(hud.preview_fish_ui)
	new_fish.unhovered.connect(hud.end_fish_preview)


## TEMPORARY for testing: F drops food, G drops a coin at the mouse, T fills the tank with test schools
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("place_food"):
		spawn_food(get_global_mouse_position())
	elif event.is_action_pressed("place_coin"):
		spawn_coin(get_global_mouse_position())
	elif event.is_action_pressed("test_fill"):
		test_fill()


## makes a food pellet at pos and gives it the water rect so it knows where the bottom is
func spawn_food(pos: Vector2):
	var food = FOOD.instantiate()
	food.position = pos
	food.water = Rect2(water.position, water.size)
	food_container.add_child(food)


## makes a coin at pos (coins don't sink, but get water anyway like every pickup)
func spawn_coin(pos: Vector2, value: int = 1):
	var coin = COIN.instantiate()
	coin.position = pos
	coin.value = value
	coin.water = Rect2(water.position, water.size)
	coin_container.add_child(coin)


## called when a fish drops a coin
func on_coin_dropped(value: int):
	var area = Rect2(water.position, water.size).grow(-30)
	var point = Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
	spawn_coin(point, value)


## TEMPORARY for testing: spawns 3 random schooling species, 2-5 fish each, grouped near a random spot. free, no coins spent
func test_fill():
	## load every FishData that schools (same folder loading as the shop)
	var schoolers: Array[FishData] = []
	for file_name in DirAccess.get_files_at("res://data/fish/"):
		file_name = file_name.trim_suffix(".remap")
		if file_name.ends_with(".tres"):
			var data = load("res://data/fish/" + file_name)
			if data.schools:
				schoolers.append(data)
	schoolers.shuffle()
	
	var area = Rect2(water.position, water.size).grow(-40)
	for data in schoolers.slice(0, 3):
		var spot = Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		for i in randi_range(2, 5):
			spawn_fish(data, spot + Vector2(randf_range(-20, 20), randf_range(-20, 20)))
