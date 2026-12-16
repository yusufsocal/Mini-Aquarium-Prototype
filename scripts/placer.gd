extends Node2D

var fish_data: FishData
@onready var ghost = $Ghost

signal placed(data, pos)


func start_placing(data):
	fish_data = data
	ghost.texture = data.icon
	ghost.visible = true

## place: dont place if bool is false, only cancel
func stop_placing(place: bool):
	ghost.visible = false
	
	if place:
		placed.emit(fish_data, ghost.global_position)
	
	fish_data = null

func _unhandled_input(event):
	if not fish_data: return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		stop_placing(true)
	
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT) or event.is_action_pressed("ui_cancel"):
		stop_placing(false)

func _process(_delta: float) -> void:
	if fish_data: ghost.global_position = get_global_mouse_position()
