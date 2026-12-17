extends Pickup

## a coin lying in the water, plays the spin animation (doesn't sink, sink_speed stays 0)

## how many coins you get when it's collected
@export var value: int = 1

## spin animation speed (frames per second)
const ANIM_FPS = 12.0

## time counter for the spin animation
var anim_time := 0.0

@onready var sprite = %Sprite2D
const POPUP = preload("res://scenes/pickups/popup.tscn")


## random start frame so coins don't spin in sync
func _ready() -> void:
	anim_time = randf() * sprite.hframes / ANIM_FPS


## runs Pickup's _process (sinking) first, then steps the spin animation
func _process(delta: float) -> void:
	super(delta)
	anim_time += delta
	sprite.frame = int(anim_time * ANIM_FPS) % sprite.hframes


## adds the coin's value to the player's coins, then removes it
func collect(by) -> void:
	if collected:
		return
	Currency.add_coins(value)
	var popup = POPUP.instantiate()
	popup.setup(value)
	popup.position = position
	get_parent().add_child(popup)
	super(by)
	


## clicking the coin collects it (by = null since no fish picked it up)
func _input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		collect(null)
