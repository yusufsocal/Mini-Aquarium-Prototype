extends Label


func setup(amount):
	text = "+" + str(amount)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = create_tween()
	tween.set_parallel()
	tween.tween_property(self, "position", position + Vector2(0,-50), 0.6)
	tween.tween_property(self, "modulation:a", 0.0, 0.6)
	tween.chain().tween_callback(queue_free)
