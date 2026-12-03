extends Area2D
## Orbe de maná: recarga el maná del jugador al tocarlo.

@export var mana_amount: float = 50.0
@export var bob_height: float = 2.0
@export var bob_speed: float = 4.0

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

	if not body.has_method("set_mana"):
		return

	collected = true
	Game.play_sfx("mana", 0.0)
	body.call("set_mana", float(body.get("current_mana")) + mana_amount)

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.8, 1.8), 0.25)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)
