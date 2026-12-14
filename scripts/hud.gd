extends CanvasLayer

@onready var shop = %Shop
@onready var dim = %"black dim"


func _ready() -> void:
	shop.close_requested.connect(close_shop)


func _unhandled_input(event: InputEvent) -> void:
	if shop.visible and event.is_action_pressed("close_hud"):
		close_shop()


func open_shop() -> void:
	shop.visible = true
	dim.visible = true


func close_shop() -> void:
	shop.visible = false
	dim.visible = false
