extends PanelContainer

## Emitted when the player presses the shop's close button.
## The HUD listens to this and decides what to do.
signal close_requested

## Emitted when the player presses an item in the shop
## The HUD listens to decide what to do again
signal item_clicked(item)

const FISH_FOLDER = "res://data/fish/"

# this is just importing fr
const ITEM_SCENE = preload("res://scenes/menus/shop_item.tscn")

# The catalogue: every fish that exists, as FishData. Filled once, never changed.
var fish_list: Array[FishData] = []

@onready var grid = %ShopGrid
@onready var search = %Search


# Loads all fish, sorts them by price (cheapest first) and fills the grid.
func _ready() -> void:
	load_all_fish()
	fish_list.sort_custom(func(a,b): return a.price < b.price)
	show_list(fish_list)


# Reads every .tres in the fish folder and keeps the FishData in fish_list.
func load_all_fish() -> void:
	for file_name in DirAccess.get_files_at(FISH_FOLDER):
		# export messes up names 
		file_name = file_name.trim_suffix(".remap")
		if file_name.ends_with(".tres"):
			fish_list.append(load(FISH_FOLDER + file_name))


# Throws away the slots in the grid and makes one new slot per fish in `list`.
# `list` can be the whole catalogue, or a sorted/filtered copy of it.
func show_list(list: Array[FishData]) -> void:
	for slot in grid.get_children():
		slot.queue_free()

	for fish in list:
		var slot = ITEM_SCENE.instantiate()
		slot.data = fish
		grid.add_child(slot)
		slot.clicked.connect(_on_item_clicked)


func _on_item_clicked(item):
	if Currency.coins < item.data.price:
		return
	item_clicked.emit(item.data)


# Close (X) button: asks the HUD to close the shop.
func _on_close_button_pressed() -> void:
	close_requested.emit()


# Search bar: shows only fish whose name contains the typed text.
func _on_line_edit_text_changed(new_text: String) -> void:
	var query := new_text.to_lower()
	if query == "":
		show_list(fish_list)
		return
	var result: Array[FishData] = []
	result.assign(fish_list.filter(func(fish): return fish.display_name.to_lower().contains(query)))
	show_list(result)


# Drops the search bar's focus when you stop typing (Enter/Escape/click away).
func _on_line_edit_editing_toggled(toggled_on: bool) -> void:
	if not toggled_on:
		search.release_focus()
