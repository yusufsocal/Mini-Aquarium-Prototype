extends Resource

class_name FishData

@export var price: int
@export var icon: Texture2D
@export var display_name: String
@export var speed: float = 100.0
## speed multiplier when dashing at food/coins up close
@export var dash_mult: float = 2.5
## where the mouth is, in sprite pixels from the sprite's center, with the fish facing left
@export var mouth_offset: Vector2 = Vector2(-6, 0)
## how much hunger (0-100, 100 = full) the fish loses per minute
@export var hunger_drain: float = 2.5
## value of each coin this fish makes
@export var coin_value: int = 1
## about how many seconds between coins (randomized a bit per drop)
@export var coin_interval: float = 30.0
## true = swims in a school with others of the same species
@export var schools: bool = false
