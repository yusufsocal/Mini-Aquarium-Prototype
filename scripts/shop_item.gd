extends PanelContainer

@export var label: String
@export var price: int
@export var icon: Texture2D

@onready var title = $VBoxContainer/Label
@onready var buy = $VBoxContainer/Button
@onready var image = $VBoxContainer/TextureRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title.text = label
	buy.text = str(price) + " coins"
	image.texture = icon
