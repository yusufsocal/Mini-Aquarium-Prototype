extends CanvasLayer

@onready var shop = %Shop
@onready var dim = %"black dim"
@onready var coins_label = %CoinLabel
@onready var gems_label = %GemLabel


## Emitted when player presses a shop item
signal start_placing(data)


# Sets the labels to the current amounts and connects to the shop and Currency signals.
func _ready() -> void:
	shop.close_requested.connect(close_shop)
	update_coins(Currency.coins)
	update_gems(Currency.gems)
	Currency.coins_changed.connect(update_coins)
	Currency.gems_changed.connect(update_gems)
	shop.item_clicked.connect(place_item)


func place_item(item):
	close_shop()
	start_placing.emit(item)
	


# Closes the shop on the close_hud key (Escape) while it is open.
func _unhandled_input(event: InputEvent) -> void:
	if shop.visible and event.is_action_pressed("close_hud"):
		close_shop()


# Cart button: toggles the shop open/closed.
func shop_pressed() -> void:
	if shop.visible:
		close_shop()
	else:
		open_shop()

# Shows the shop and the dim behind it.
func open_shop() -> void:
	shop.visible = true
	dim.visible = true


# Hides the shop and the dim.
func close_shop() -> void:
	shop.visible = false
	dim.visible = false
	
# Puts the new coin amount in the coin label.
func update_coins(new) -> void:
	coins_label.text = str(new)
	
# Puts the new gem amount in the gem label.
func update_gems(new) -> void:
	gems_label.text = str(new)
	
