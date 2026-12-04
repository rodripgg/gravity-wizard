extends Area2D
## Orbe de maná: recarga el maná del jugador al tocarlo.
## Flota, brilla (halo morado que late) y suelta chispas para leerse de un vistazo.

@export var mana_amount: float = 50.0
@export var bob_height: float = 2.0
@export var bob_speed: float = 4.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var glow: Sprite2D = $Glow
@onready var sparkles: CPUParticles2D = $Sparkles

var collected: bool = false
var time: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	time = randf() * TAU


func _process(delta: float) -> void:
	if collected:
		return

	time += delta
	var bob: float = sin(time * bob_speed) * bob_height
	sprite.position.y = bob
	glow.position.y = bob
	var pulse: float = 0.5 + 0.5 * sin(time * 3.0)
	glow.scale = Vector2.ONE * (0.55 + 0.12 * pulse)
	glow.modulate.a = 0.4 + 0.25 * pulse


func _on_body_entered(body: Node) -> void:
	if collected:
		return

	if not body.has_method("set_mana"):
		return

	collected = true
	Game.note_collected(self)
	Game.play_sfx("mana", 0.0)
	body.call("set_mana", float(body.get("current_mana")) + mana_amount)
	FX.magic(global_position, 18, 110.0)
	FX.float_text(global_position, "+%d" % int(mana_amount))
	FX.shake(0.08)
	sparkles.emitting = false

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.8, 1.8), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	tween.tween_property(glow, "scale", Vector2(1.6, 1.6), 0.25)
	tween.tween_property(glow, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)


## Al volver a un punto de control: el orbe ya estaba recogido.
func restore_collected() -> void:
	collected = true
	queue_free()
