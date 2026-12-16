extends PanelContainer

## Emitted when the player clicks this item. The shop can listen to it later
## to start buying/placing the fish.
signal clicked(item)

@onready var name_label = %Name
@onready var price_label = %Amount
@onready var icon_rect = %Icon
@onready var shadow_rect = %Shadow

var data: FishData  # set by the shop before the slot is added


# Fills the slot from its FishData and connects hover + coin-change signals.
func _ready() -> void:
	name_label.text = data.display_name
	price_label.text = str(data.price)
	icon_rect.texture = data.icon
	shadow_rect.texture = data.icon  # same pic, shadow (dark)
	# light up a little while the mouse is over the slot
	mouse_entered.connect(entered)
	mouse_exited.connect(exited)
	Currency.coins_changed.connect(update_text)
	update_text(Currency.coins)
	
# Turns the price red when the player can't afford this fish.
func update_text(new):
	if new < data.price:
		price_label.add_theme_color_override("font_color", Color.RED)
	else:
		price_label.remove_theme_color_override("font_color")

# Mouse over the slot: brighten it and lift the fish 1px.
func entered(): 
	self_modulate = Color(1.08, 1.08, 1.08)
	icon_rect.position.y -= 1
	

# Mouse left the slot: undo the brighten and lift.
func exited(): 
	self_modulate = Color.WHITE
	icon_rect.position.y += 1

# Left click on the slot: emits clicked with this slot.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)
