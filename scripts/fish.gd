extends Area2D

## to slow down when you are near dest
const SLOW_RADIUS = 80
const ACCEL = 250
## check how close you are to other mates in same school
const SEP_RADIUS = 50
## how close you are to the leader
const FOLLOW_RADIUS = 100
## max distance up or down a new dest can be from the fish
const MAX_Y_CHANGE = 200.0

## These 2 are set by the aquarium.gd when a new fish is created
## data is just data, water is where the fish is allowed to swim to
var data: FishData
var water: Rect2

## a point fish chooses and swims towards
var dest: Vector2

## fish's current movement speed
var velocity := Vector2.ZERO

## first fish of this species in the tank, updated every frame in _process
var leader

## which side the next dest is on (true = right third, false = left third)
var go_right := false

@onready var sprite = %Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.texture = data.icon
	go_right = randf() < 0.5
	dest = pick_next_dest()

## picks a new dest when arrived, then moves (looks are handled by fish_visuals.gd on the Sprite2D)
func _process(delta: float) -> void:
	leader = get_leader()
	if data.schools and leader != self:
		if global_position.distance_to(leader.global_position) < FOLLOW_RADIUS:
			dest = leader.dest
		else:
			dest = leader.global_position
	elif global_position.distance_to(dest) < 10:
		dest = pick_next_dest()
	wander(delta)

## push away from school mates that are closer than SEP_RADIUS
func get_separation() -> Vector2:
	var push = Vector2(0,0)
	for mate in find_school():
		var offset = global_position - mate.global_position
		var dist = offset.length()
		
		if dist > SEP_RADIUS:
			continue
		
		if dist == 0:
			offset = Vector2.RIGHT.rotated(randf() * TAU)
			dist = 0.01 # to avoid dividing by 0
		
		var strength = 1 - dist / SEP_RADIUS
		push += offset.normalized() * strength
		
	return push


## random point inside the given rect (not used anymore but I'll leave it)
func get_random_point_in_water(rect: Rect2) -> Vector2:
	var x := randf_range(rect.position.x, rect.end.x)
	var y := randf_range(rect.position.y, rect.end.y)
	return Vector2(x, y)


## other fish of the same species in the tank
func find_school() -> Array:
	var mates = []
	for fish in get_parent().get_children():
		if fish.data == data and fish != self:
			mates.append(fish)
	return mates
	
## first fish of this species in the tank (can be itself)
func get_leader() -> Area2D:
	for fish in get_parent().get_children():
		if fish.data == data:
			return fish
	return null

## next dest: x in the left or right third (alternating), y within MAX_Y_CHANGE of the fish
func pick_next_dest() -> Vector2:
	var rect = water.grow(-60)
	var third = rect.size.x / 3.0
	
	var x
	if go_right:
		x = randf_range(rect.end.x - third, rect.end.x)
	else:
		x = randf_range(rect.position.x, rect.position.x + third)
	go_right = not go_right
	
	var y = global_position.y + randf_range(-MAX_Y_CHANGE, MAX_Y_CHANGE)
	y = clamp(y, rect.position.y, rect.end.y)
	
	return Vector2(x, y)

## steers velocity toward dest and moves the fish
func wander(delta):
	var dir = (dest - global_position).normalized()
	var distance = global_position.distance_to(dest)
	
	## full speed far away, slows down inside SLOW_RADIUS
	var speed = data.speed
	if distance < SLOW_RADIUS:
		speed = data.speed * (distance / SLOW_RADIUS)
	
	var desired = dir * speed
	if data.schools and self != leader:
		desired += get_separation() * data.speed
	
	velocity = velocity.move_toward(desired, ACCEL * delta)
	global_position += velocity * delta
