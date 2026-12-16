extends Resource

class_name FishData

@export var price: int
@export var icon: Texture2D
@export var display_name: String
@export var speed: float = 100.0
## true = swims in a school with others of the same species
@export var schools: bool = false
