extends PanelContainer

## Emitted when the player presses the shop's close button.
## The HUD listens to this and decides what to do.
signal close_requested


func _on_close_button_pressed() -> void:
	close_requested.emit()
