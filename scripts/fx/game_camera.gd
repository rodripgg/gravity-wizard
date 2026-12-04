extends Camera2D
## Cámara del jugador.
## - Mira un poco hacia delante (hacia donde camina el mago) y hacia el lado de
##   su gravedad, para que se vea lo que viene.
## - Permite salir un poco de los límites del nivel (el nivel rellena ese margen
##   con terreno): así el mago nunca queda pegado al borde de la pantalla y en
##   móviles no lo tapan los botones táctiles.
## - Temblor por "trauma": FX.shake(cantidad) lo suma y decae solo.

@export var look_ahead: float = 34.0
@export var look_ahead_speed: float = 2.5
## Desplazamiento hacia el lado de la gravedad (el mago queda algo por encima del centro).
@export var gravity_bias: float = 16.0
@export var gravity_bias_touch: float = 30.0
@export var max_shake_offset: float = 9.0
@export var max_shake_rotation: float = 0.025
@export var trauma_decay: float = 1.6

## Margen extra de los límites (en px de mundo) a cada lado: izquierda, arriba, derecha, abajo.
const PAD_DESKTOP: Vector4 = Vector4(54, 54, 54, 54)
const PAD_TOUCH: Vector4 = Vector4(108, 90, 126, 126)

var level_bounds: Rect2 = Rect2()
var trauma: float = 0.0
var noise_t: float = 0.0
var framing: Vector2 = Vector2.ZERO
var last_touch_mode: bool = false


func setup_bounds(bounds: Rect2) -> void:
	level_bounds = bounds
	apply_limits()


func apply_limits() -> void:
	if level_bounds.size == Vector2.ZERO:
		return
	last_touch_mode = Game.touch_mode
	var pad: Vector4 = PAD_TOUCH if Game.touch_mode else PAD_DESKTOP
	limit_left = int(level_bounds.position.x - pad.x)
	limit_top = int(level_bounds.position.y - pad.y)
	limit_right = int(level_bounds.end.x + pad.z)
	limit_bottom = int(level_bounds.end.y + pad.w)


func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 1.0)


func _process(delta: float) -> void:
	if last_touch_mode != Game.touch_mode:
		apply_limits()

	var player: Node = get_parent()
	var target: Vector2 = Vector2.ZERO
	if player != null and not player.get("is_dead"):
		var vel: Vector2 = player.get("velocity")
		var facing: float = float(player.get("facing_dir"))
		var g: Vector2 = player.get("gravity_dir")
		var ahead: float = facing * look_ahead if abs(vel.x) > 20.0 else framing.x
		var bias: float = gravity_bias_touch if Game.touch_mode else gravity_bias
		target = Vector2(ahead, g.y * bias)
	framing = framing.lerp(target, clamp(look_ahead_speed * delta, 0.0, 1.0))

	trauma = max(trauma - trauma_decay * delta, 0.0)
	noise_t += delta * 40.0
	var s: float = trauma * trauma
	var shake: Vector2 = Vector2(sin(noise_t * 1.7) + sin(noise_t * 3.1) * 0.5, cos(noise_t * 2.3) + sin(noise_t * 4.3) * 0.5) * 0.66
	offset = framing + shake * max_shake_offset * s
	rotation = sin(noise_t * 1.3) * max_shake_rotation * s
