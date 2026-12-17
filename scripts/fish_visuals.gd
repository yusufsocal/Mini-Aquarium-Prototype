extends Sprite2D

## all the looks of the fish: turning around, bobbing and tilting
## only reads velocity/data from the fish, never moves the fish itself

## sprite scale
const SIZE = 2
## how fast the fish turns around (scale units per second)
const TURN_SPEED = 12.5
## seconds after a turn before the fish is allowed to turn again (stops rapid flip-flopping)
const TURN_COOLDOWN = 0.8
## how many times per second-ish the fish bobs (radians per second)
const BOB_FREQ = 6.0
## how far the sprite bobs (pixels) at full speed
const BOB_AMOUNT = 3.0
## max nose up/down tilt in radians (0.35 = about 20 degrees)
const MAX_TILT = 0.35
## how fast the tilt follows the movement
const TILT_SPEED = 4.0

## the scale.x the fish is turning toward (SIZE = facing left, -SIZE = facing right)
var facing: float = SIZE
## counts down after a turn, can only turn again when it's 0 or less
var turn_cooldown := 0.0
## time counter that drives the bob wave
var time := 0.0
## random start point of the wave so fish don't bob in sync
var phase := 0.0

## the fish this sprite belongs to
@onready var fish = get_parent()


func _ready() -> void:
	scale = Vector2(SIZE, SIZE)
	phase = randf() * TAU

## runs after the fish's _process (parents go first), so velocity is already updated
func _process(delta: float) -> void:
	turn(delta)
	animate(delta)


## squashes scale.x toward SIZE or -SIZE so the fish looks like it turns around
func turn(delta):
	## only pick a new side when clearly moving left or right (no flicker when going straight up/down)
	turn_cooldown -= delta
	if turn_cooldown <= 0:
		if fish.velocity.x < -2.5 and facing != SIZE:
			facing = SIZE
			turn_cooldown = TURN_COOLDOWN
		elif fish.velocity.x > 2.5 and facing != -SIZE:
			facing = -SIZE
			turn_cooldown = TURN_COOLDOWN
	
	scale.x = move_toward(scale.x, facing, TURN_SPEED * delta)
	
	## mirror the mouth and body with the turn. they sit on the fish (not this sprite) so they never squash to 0 width
	var flip = scale.x / SIZE  ## 1 = facing left, -1 = facing right, in between while turning
	fish.mouth.position = Vector2(fish.data.mouth_offset.x * SIZE * flip, fish.data.mouth_offset.y * SIZE)
	fish.body_shape.position.x = fish.body_offset_x * flip


## bob and tilt, only moves/rotates the sprite, never the fish itself
func animate(delta):
	time += delta
	var velocity: Vector2 = fish.velocity
	
	## 0 when still, 1 at full speed, so fast fish wobble more
	var speed_ratio = clamp(velocity.length() / fish.data.speed, 0.0, 1.0)
	
	## bob sideways to the movement: up/down when swimming sideways, left/right when swimming up/down
	var side = velocity.normalized().orthogonal()
	position = side * sin(time * BOB_FREQ + phase) * BOB_AMOUNT * speed_ratio
	
	## tilt nose toward where it swims; sign flips depending on which way the fish faces
	var face_sign = 1.0 if facing < 0 else -1.0
	var target_tilt = clamp(velocity.y / fish.data.speed, -1.0, 1.0) * MAX_TILT * face_sign
	rotation = lerp_angle(rotation, target_tilt, TILT_SPEED * delta)
