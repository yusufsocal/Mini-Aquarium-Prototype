extends Area2D

signal coin_dropped(value)
signal clicked(fish)
## mouse moved onto / off this fish (for the hover preview of the info panel)
signal hovered(fish)
signal unhovered(fish)

## to slow down when you are near dest
const SLOW_RADIUS = 40
const ACCEL = 125
## check how close you are to other mates in same school
const SEP_RADIUS = 25
## how close you are to the leader
const FOLLOW_RADIUS = 50
## max distance up or down a new dest can be from the fish
const MAX_Y_CHANGE = 100.0
## radius for checking food and coins
const DETECT_RADIUS = 75
## how fast velocity can change while chasing food/coins (normal is ACCEL)
const CHASE_ACCEL = 300
## inside this distance to a pickup the fish dashes (speed * data.dash_mult)
const DASH_RANGE = 60
## seconds before a fish can dash again
const DASH_COOLDOWN = 3.0
## how fast the fish slows down when it's going faster than it wants (after a dash), stronger than ACCEL
const BRAKE_ACCEL = 450
## how much speed is kept right after a bite (0.35 = keeps 35%), so the fish stops at the food instead of flying past
const BITE_SLOWDOWN = 0.35
## at or above this hunger the fish is full and ignores food (still grabs coins)
const FULL_AT = 90.0
## below this hunger the fish stops making coins
const COIN_HUNGER_MIN = 20.0
## chance to rest for a bit after reaching a wander dest
const IDLE_CHANCE = 0.3
## how long a rest lasts (random between these, seconds)
const IDLE_TIME_MIN = 1.0
const IDLE_TIME_MAX = 3.0
## slowest a wander trip can be, as a part of data.speed (fastest is 1.0)
const TRIP_SPEED_MIN = 0.6

## what the fish is doing right now
## WANDER: swimming between random dests, FOLLOW: following its school leader
## CHASE: going for food/coin, IDLE: resting at a dest
enum State { WANDER, FOLLOW, CHASE, IDLE }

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

## how full the fish is, 100 = full, 0 = starving. drains by data.hunger_drain per minute
var hunger := 80.0

## counts down to the next coin, restarts at data.coin_interval after a coin is made
var coin_timer := 0.0
## true when the timer hit 0 but the fish was too hungry, the coin comes as soon as hunger is above COIN_HUNGER_MIN again
var coin_ready := false

## current state, see the State enum
var state := State.WANDER
## counts down for timed states (IDLE)
var state_timer := 0.0
## the pickup being chased in CHASE
var target: Pickup = null
## random speed for the current wander trip (part of data.speed), followers copy their leader's
var trip_speed := 1.0
## true once the dash kick happened for the current chase, so it only kicks once
var dashing := false
## counts down after a dash, can only dash again when it's 0 or less
var dash_cooldown := 0.0

## which side the next dest is on (true = right third, false = left third)
var go_right := false

@onready var sprite = %Sprite2D
## small area at the front of the fish, eats/collects pickups it touches (only sees the pickups layer)
@onready var mouth = %Mouth
@onready var body_shape = $CollisionShape2D

## body x offset when facing left, fish_visuals.gd mirrors it when the fish turns
var body_offset_x := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.texture = data.icon
	fit_body_shape()
	## random first wait so new fish don't all drop at the same time
	coin_timer = data.coin_interval * randf_range(0.3, 1.0)
	go_right = randf() < 0.5
	start_trip()
	## pass the built-in Area2D hover signals on as our own, with the fish attached
	mouse_entered.connect(func(): hovered.emit(self))
	mouse_exited.connect(func(): unhovered.emit(self))

## decides the state, lets that state set dest, then moves (looks are handled by fish_visuals.gd on the Sprite2D)
func _process(delta: float) -> void:
	leader = get_leader()
	drain_hunger(delta)
	tick_coin_timer(delta)
	update_state(delta)
	match state:
		State.CHASE:
			chase()
		State.FOLLOW:
			follow()
		State.WANDER:
			wander()
		## IDLE just waits for its timer
	move(delta)


## picks the state for this frame. order matters: food/coins > school > idle > wander
func update_state(delta) -> void:
	state_timer -= delta
	dash_cooldown -= delta
	
	## the dash kick is per chase, so reset it whenever the fish isn't chasing
	if state != State.CHASE:
		dashing = false
	
	target = find_closest_pickup()
	if target != null:
		state = State.CHASE
		return
	
	if is_follower():
		state = State.FOLLOW
		return
	
	## resting until the timer runs out (but food above still wakes it up)
	if state == State.IDLE and state_timer > 0:
		return
	
	## coming back from another state: start a fresh trip instead of finishing an old dest
	if state != State.WANDER:
		start_trip()
	state = State.WANDER


## makes the body collision fit the visible pixels of this fish's sprite (each fish has its own shape)
func fit_body_shape() -> void:
	var used = data.icon.get_image().get_used_rect()
	var s = sprite.scale.y
	var shape = RectangleShape2D.new()
	shape.size = Vector2(used.size) * s
	body_shape.shape = shape
	body_shape.position = (Vector2(used.position) + Vector2(used.size) / 2 - data.icon.get_size() / 2) * s
	body_offset_x = body_shape.position.x


## lowers hunger over time (hunger_drain is per minute, delta is seconds, so / 60)
func drain_hunger(delta) -> void:
	hunger = max(hunger - data.hunger_drain / 60.0 * delta, 0.0)


## counts down to 0, then the coin is ready. it drops once the fish isn't too hungry, then the timer restarts
func tick_coin_timer(delta) -> void:
	if not coin_ready:
		coin_timer -= delta
		if coin_timer <= 0:
			coin_timer = 0
			coin_ready = true
	
	if coin_ready and hunger > COIN_HUNGER_MIN:
		coin_ready = false
		coin_timer = data.coin_interval
		coin_dropped.emit(data.coin_value)

## called by food when eaten, fills hunger up (never above 100)
func feed(amount: float) -> void:
	hunger = min(hunger + amount, 100.0)


## true if this fish swims in a school and isn't the leader
func is_follower() -> bool:
	return data.schools and leader != self


## swim so the mouth (not the center) reaches the target, collect it when the mouth touches it
func chase() -> void:
	dest = target.global_position - mouth.position
	if mouth.overlaps_area(target):
		## only a food bite stops the fish, coins are just grabbed on the way
		if target.is_in_group("food"):
			velocity *= BITE_SLOWDOWN
		dashing = false
		target.collect(self)
		target = null


## close to the leader: go where the leader goes. far away: catch up to the leader first
func follow() -> void:
	if global_position.distance_to(leader.global_position) < FOLLOW_RADIUS:
		dest = leader.dest
	else:
		dest = leader.global_position


## when arrived: sometimes rest for a bit, otherwise start the next trip
func wander() -> void:
	if global_position.distance_to(dest) < 5:
		if randf() < IDLE_CHANCE:
			state = State.IDLE
			state_timer = randf_range(IDLE_TIME_MIN, IDLE_TIME_MAX)
		else:
			start_trip()


## new wander dest with a new random speed
func start_trip() -> void:
	dest = pick_next_dest()
	trip_speed = randf_range(TRIP_SPEED_MIN, 1.0)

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
	var rect = water.grow(-30)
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

## steers velocity toward dest and moves the fish. speed/accel depend on the state
func move(delta) -> void:
	var to_dest = dest - global_position
	var distance = to_dest.length()
	var dir = to_dest.normalized()
	
	var speed = data.speed * trip_speed
	var accel = ACCEL
	match state:
		State.CHASE:
			## reacts faster, and dashes when close
			accel = CHASE_ACCEL
			speed = data.speed
			## only dash at food (not coins): if already dashing, or if in range and the cooldown is over
			var is_food = target != null and target.is_in_group("food")
			if is_food and distance < DASH_RANGE and (dashing or dash_cooldown <= 0):
				speed = data.speed * data.dash_mult
				## instant kick to dash speed the first frame in range (skips the smooth speed-up)
				if not dashing:
					dashing = true
					velocity = dir * speed
					dash_cooldown = DASH_COOLDOWN
		State.FOLLOW:
			## same pace as the leader when close (keeps the school together), full speed to catch up
			if global_position.distance_to(leader.global_position) < FOLLOW_RADIUS:
				speed = data.speed * leader.trip_speed
			else:
				speed = data.speed
		State.IDLE:
			speed = 0
	
	## full speed far away, slows down inside SLOW_RADIUS. never while chasing so it dashes straight in
	if state != State.CHASE and distance < SLOW_RADIUS:
		speed *= distance / SLOW_RADIUS
	
	var desired = dir * speed
	if is_follower():
		desired += get_separation() * data.speed
	
	## going faster than wanted (e.g. right after a dash): brake hard instead of gliding for ages
	if velocity.length() > desired.length():
		accel = max(accel, BRAKE_ACCEL)
	
	velocity = velocity.move_toward(desired, accel * delta)
	global_position += velocity * delta

## checks for coins/foods in the radius DETECT_RADIUS
func find_closest_pickup() -> Pickup:
	var closest = null
	var closest_dist = DETECT_RADIUS
	for item in get_tree().get_nodes_in_group("food") + get_tree().get_nodes_in_group("coin"):
		if item.collected:
			continue
		## full fish don't go for food, only coins
		if item.is_in_group("food") and hunger >= FULL_AT:
			continue
		var dist = global_position.distance_to(item.global_position)
		if closest_dist > dist:
			closest = item
			closest_dist = dist
	return closest


func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)


## turns the white selection outline on/off (each fish has its own copy of the outline material)
func set_outline(on: bool) -> void:
	sprite.material.set_shader_parameter("enabled", on)
