extends Node

signal coins_changed(new_amount)
signal gems_changed(new_amount)

var coins: int = 2000

var gems: int = 0

# Adds coins and announces the new amount.
func add_coins(amount):
	coins += amount
	coins_changed.emit(coins)
	
# Adds gems and announces the new amount.
func add_gems(amount):
	gems += amount
	gems_changed.emit(gems)
	
# Takes the coins and returns true if there are enough, otherwise changes nothing and returns false.
func spend_coins(spent) -> bool:
	if spent <= coins: 
		coins -= spent
		coins_changed.emit(coins)
		return true
	return false
	
# Takes the gems and returns true if there are enough, otherwise changes nothing and returns false.
func spend_gems(spent) -> bool:
	if spent <= gems: 
		gems -= spent
		gems_changed.emit(gems)
		return true
	return false
