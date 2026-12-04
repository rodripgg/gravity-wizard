extends StaticBody2D
## Bloque frágil: aguanta al mago y a las cajas normales, pero se rompe cuando una
## caja de plomo cae sobre él (ver gravity_box.gd, check_break).
## Al romperse, los bloques frágiles vecinos se derrumban en cadena: un tramo de
## bloques frágiles cae entero.

const CHAIN_DELAY: float = 0.06

var broken: bool = false


func _ready() -> void:
	add_to_group("fragile")


func break_block() -> void:
	if broken:
		return
	broken = true
	Game.play_sfx("mechanism", 0.2)
	FX.burst(global_position, Color(0.73, 0.52, 0.38), 18, 120.0, Vector2.ZERO, 180.0, 0.5, Vector2(0, 300), 2.6)
	FX.burst(global_position, FX.DUST, 10, 80.0, Vector2.ZERO, 180.0, 0.4, Vector2.ZERO, 2.0)
	FX.shake(0.3)
	$CollisionShape2D.set_deferred("disabled", true)
	visible = false
	for other in get_tree().get_nodes_in_group("fragile"):
		var b: Node2D = other as Node2D
		if b != self and not b.get("broken") and b.global_position.distance_to(global_position) < 19.0:
			get_tree().create_timer(CHAIN_DELAY, false).timeout.connect(b.break_block)
	get_tree().create_timer(1.0, false).timeout.connect(queue_free)
