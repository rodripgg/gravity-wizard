class_name UISounds
## Conecta el sonido de clic a todos los botones bajo un nodo.


static func connect_buttons(root: Node) -> void:
	for child in root.find_children("*", "BaseButton", true, false):
		var button: BaseButton = child
		if not button.pressed.is_connected(_on_pressed):
			button.pressed.connect(_on_pressed)


static func _on_pressed() -> void:
	Game.play_sfx("ui", 0.0)
