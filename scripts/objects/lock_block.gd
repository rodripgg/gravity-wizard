extends StaticBody2D
## Bloque con candado: sólido hasta que el jugador recoge una llave
## con el mismo lock_id.

@export var lock_id: int = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var unlocked: bool = false


func _ready() -> void:
	add_to_group("lock_blocks")


func unlock(id: int) -> void:
	if unlocked or id != lock_id:
		return

	unlocked = true
	collision_shape.set_deferred("disabled", true)

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(0.2, 0.2), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)
