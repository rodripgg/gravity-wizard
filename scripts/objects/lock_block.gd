extends StaticBody2D
## Bloque con candado: sólido hasta que el jugador recoge una llave
## con el mismo lock_id.

@export var lock_id: int = 0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var unlocked: bool = false


func _ready() -> void:
	add_to_group("lock_blocks")


func unlock(id: int, instant: bool = false) -> void:
	if unlocked or id != lock_id:
		return

	unlocked = true
	collision_shape.set_deferred("disabled", true)
	if instant:
		queue_free()
		return
	var delay: float = 0.05 * float(get_index() % 8)
	get_tree().create_timer(0.2 + delay).timeout.connect(func() -> void:
		if is_inside_tree():
			FX.burst(global_position, Color(0.95, 0.75, 0.3), 10, 90.0, Vector2.ZERO, 180.0, 0.45, Vector2(0, 260), 2.2)
			FX.shake(0.08))

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(0.2, 0.2), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)
