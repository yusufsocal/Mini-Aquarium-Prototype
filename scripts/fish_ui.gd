extends PanelContainer

## the info panel at the bottom: shows the clicked fish and keeps its numbers live

## the fish being inspected (the fish node itself, its FishData is fish.data)
var fish
## true when opened by a click: stays open until a click elsewhere or Escape. false = just a hover preview
var pinned := false

@onready var name_label = %FishName
@onready var hunger_bar = %HungerBar
@onready var coin_timer_label = %CoinTimer
@onready var coin_value_label = %CoinValue
@onready var rarity_label = %Rarity
@onready var school_label = %SchoolLabel
@onready var viewport = %FishViewport
@onready var fishcam = %FishCam


func _ready():
	viewport.world_2d = get_viewport().world_2d

## opens the panel for this fish and fills in the things that never change
func show_fish(new_fish) -> void:
	## move the outline from the old fish (if it still exists) to the new one
	if is_instance_valid(fish) and fish != new_fish:
		fish.set_outline(false)
	new_fish.set_outline(true)
	fish = new_fish
	visible = true
	name_label.text = fish.data.display_name
	coin_value_label.text = str(fish.data.coin_value)
	rarity_label.text = "Common" ## placeholder until rarity exists


## click: open the panel for this fish and keep it open
func pin(new_fish) -> void:
	show_fish(new_fish)
	pinned = true


## hover: show this fish, unless another fish is pinned
func preview(new_fish) -> void:
	if pinned:
		return
	show_fish(new_fish)


## hover ended: close, but only if it's a preview and of this same fish
## (moving fast from fish A to B can send "B entered" before "A left")
func end_preview(old_fish) -> void:
	if pinned or old_fish != fish:
		return
	hide_panel()


## closes the panel, forgets the fish and unpins
func hide_panel() -> void:
	if is_instance_valid(fish):
		fish.set_outline(false)
	visible = false
	fish = null
	pinned = false


## while open: updates hunger, the coin timer and the school every frame
func _process(_delta: float) -> void:
	if not visible:
		return
	## the fish got removed (sold, tank closed...), nothing to show anymore
	if not is_instance_valid(fish):
		hide_panel()
		return
	
	fishcam.global_position = fish.global_position
	
	hunger_bar.value = fish.hunger
	
	## coin_ready only stays true while the fish is too hungry to drop it
	if fish.coin_ready:
		coin_timer_label.text = "Hungry!"
		coin_timer_label.add_theme_color_override("font_color", Color(0.75, 0.2, 0.2))
	else:
		coin_timer_label.remove_theme_color_override("font_color")
		coin_timer_label.text = str(ceili(fish.coin_timer)) + "s"
	
	var school = fish.find_school()
	if !fish.data.schools:
		school_label.text = "Likes to be alone"
	elif school.size() == 0:
		school_label.text = "No friends ):"
	else:
		school_label.text = "In a school of " + str(school.size() + 1)
