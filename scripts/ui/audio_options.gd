extends VBoxContainer
## Deslizadores de volumen de música y efectos (se guardan automáticamente).


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	add_slider("Música", Game.music_volume, Game.set_music_volume)
	add_slider("Efectos", Game.sfx_volume, _on_sfx_changed)


func add_slider(text: String, value: float, callback: Callable) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)

	var label: Label = Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(90, 0)
	row.add_child(label)

	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(200, 28)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(callback)
	row.add_child(slider)


func _on_sfx_changed(value: float) -> void:
	Game.set_sfx_volume(value)
	Game.play_sfx("ui", 0.0)
