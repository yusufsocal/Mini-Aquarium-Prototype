extends TextureButton

@onready var shop = $"../Shop"

func _on_pressed() -> void:
	shop.visible = true
	
