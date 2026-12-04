extends Area2D
## Llave: al recogerla abre todos los bloques con candado (LockBlock)
## que tengan el mismo lock_id.

@export var lock_id: int = 0
@export var bob_height: float = 2.0
@export var bob_speed: float = 3.0

@onready var sprite: Sprite2D = $Sprite2D

var collected: bool = false
var time: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if collected:
		return

	time += delta
	sprite.position.y = sin(time * bob_speed) * bob_height


func _on_body_entered(body: Node) -> void:
	if collected:
		return

	if not body.is_in_group("player"):
		return

	collected = true
	Game.note_collected(self)
	Game.play_sfx("key", 0.0)
	FX.burst(global_position, FX.GOLD, 16, 90.0, Vector2.ZERO, 180.0, 0.5, Vector2.ZERO, 2.0)
	FX.shake(0.12)
	get_tree().call_group("lock_blocks", "unlock", lock_id)
	get_tree().create_timer(0.25).timeout.connect(Game.play_sfx.bind("unlock", 0.0))

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.6, 1.6), 0.25)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)


## Al volver a un punto de control: la llave ya estaba recogida.
func restore_collected() -> void:
	collected = true
	get_tree().call_group("lock_blocks", "unlock", lock_id, true)
	queue_free()
