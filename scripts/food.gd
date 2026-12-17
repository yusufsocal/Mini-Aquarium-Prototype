extends Pickup

## a food pellet, sinks (sink_speed set in food.tscn) and gets eaten by fish

## how much hunger one pellet fills (out of 100)
@export var food_value: float = 10.0


## eaten by a fish: fills its hunger, then removes the pellet
func collect(by) -> void:
	if collected:
		return
	by.feed(food_value)
	super(by)
