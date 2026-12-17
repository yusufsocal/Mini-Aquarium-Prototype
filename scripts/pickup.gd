extends Area2D
class_name Pickup

## base for everything that lies in the water and gets picked up (food, coins and maybe more in the future)
## food sinks, coins just stay where they spawn (sink_speed 0)

## how fast it sinks (pixels per second), 0 = doesn't sink
@export var sink_speed: float = 0.0

## set by the aquarium when spawned, same as for fish
var water: Rect2

## true once something picked it up, so two fish can't collect the same one
var collected := false


## sinks down until it reaches the bottom of the water
func _process(delta: float) -> void:
	if sink_speed == 0:
		return
	global_position.y = min(global_position.y + sink_speed * delta, water.end.y)


## called by whoever picks it up (a fish now, the mouse later). removes it from the tank
## food/coin override this to add their own effect, then call super(by)
func collect(_by) -> void:
	collected = true
	queue_free()
