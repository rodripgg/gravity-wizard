extends Area2D
## Punto de control: al tocarlo, si mueres (o pulsas R) vuelves aquí.
## Rellena el maná hasta refill_mana (nunca lo baja). Rótalo 180° para el techo:
## entonces reapareces con la gravedad invertida.
## Diseño: cada tramo entre puntos de control debe resolverse por sí solo
## (no se guardan palancas ni botones, sí las llaves y orbes recogidos).

@export var refill_mana: float = 100.0

const FLAG_A: Rect2 = Rect2(209, 95, 18, 18)
const FLAG_B: Rect2 = Rect2(228, 95, 18, 18)
const INACTIVE_COLOR: Color = Color(0.55, 0.6, 0.75, 1.0)

@onready var flag: Sprite2D = $Flag

var active: bool = false
var wave_time: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	flag.modulate = INACTIVE_COLOR


func _process(delta: float) -> void:
	if not active:
		return
	wave_time += delta
	flag.region_rect = FLAG_A if int(wave_time * 6.0) % 2 == 0 else FLAG_B


func spawn_position() -> Vector2:
	# Sobre el suelo, el origen del jugador queda 17 px por encima del centro del tile;
	# en el techo (rotado), 6 px por debajo.
	if is_on_ceiling():
		return global_position + Vector2(0, -6)
	return global_position + Vector2(0, -17)


func is_on_ceiling() -> bool:
	return abs(wrapf(global_rotation, -PI, PI)) > PI / 2.0


func _on_body_entered(body: Node) -> void:
	if active or not body.is_in_group("player") or body.get("is_dead"):
		return
	var mana: float = max(float(body.get("current_mana")), refill_mana)
	body.call("set_mana", mana)
	var level: int = int(get_tree().current_scene.get("level_number"))
	Game.set_checkpoint(level, spawn_position(), Vector2.UP if is_on_ceiling() else Vector2.DOWN, mana)
	set_active(true)
	Game.play_sfx("unlock", 0.0)
	FX.burst(flag.global_position, Color(1.0, 0.45, 0.25), 14, 90.0, Vector2.ZERO, 180.0, 0.5, Vector2.ZERO, 2.0)
	FX.magic(global_position, 10, 70.0)
	FX.float_text(flag.global_position, "¡Punto de control!", Color(1, 0.9, 0.6))
	FX.shake(0.12)


func set_active(value: bool) -> void:
	# Al activarse uno, los demás vuelven a su estado inactivo.
	if value:
		for other in get_tree().get_nodes_in_group("checkpoints"):
			if other != self:
				other.call("set_active", false)
	active = value
	flag.modulate = Color.WHITE if active else INACTIVE_COLOR
	if active:
		flag.scale = Vector2(1.3, 1.3)
		create_tween().tween_property(flag, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _enter_tree() -> void:
	add_to_group("checkpoints")
