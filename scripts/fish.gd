extends Area2D

var data: FishData

@onready var sprite = %Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.texture = data.icon
	sprite.scale = Vector2(4,4)
