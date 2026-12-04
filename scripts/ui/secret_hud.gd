extends CanvasLayer
## Icono de la moneda secreta bajo la barra de maná: apagado hasta encontrarla.

const COIN: Texture2D = preload("res://assets/sprites/objects/secret_coin.png")

var icon: TextureRect


func _ready() -> void:
	icon = TextureRect.new()
	icon.texture = COIN
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size = Vector2(36, 36)
	icon.position = Vector2(20, 62)
	icon.pivot_offset = icon.size / 2.0
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon)
	var level: int = int(get_tree().current_scene.get("level_number"))
	refresh(false, Game.has_secret(level))


func refresh(animate: bool = false, found: bool = true) -> void:
	icon.modulate = Color.WHITE if found else Color(0.2, 0.15, 0.3, 0.55)
	if animate:
		icon.scale = Vector2(1.8, 1.8)
		create_tween().tween_property(icon, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
