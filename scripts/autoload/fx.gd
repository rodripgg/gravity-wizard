extends Node
## Autoload "FX": efectos de "game feel" reutilizables.
## - burst(): ráfagas de partículas (CPUParticles2D, compatibles con la web).
## - shake(): temblor de cámara (la cámara del jugador usa un sistema de "trauma").
## - hitstop(): congela el juego unas centésimas para dar peso a un impacto.
## - float_text(): texto que sube y se desvanece (p. ej. "+30" al recoger maná).

const PURPLE: Color = Color(0.72, 0.38, 1.0)
const PURPLE_LIGHT: Color = Color(0.92, 0.78, 1.0)
const DUST: Color = Color(0.96, 0.92, 0.84)
const GOLD: Color = Color(1.0, 0.84, 0.3)

var hitstop_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _scene() -> Node:
	return get_tree().current_scene


## Ráfaga de partículas. direction es la dirección media (Vector2.ZERO = en todas direcciones).
func burst(
	position: Vector2,
	color: Color = DUST,
	amount: int = 10,
	speed: float = 60.0,
	direction: Vector2 = Vector2.ZERO,
	spread: float = 180.0,
	lifetime: float = 0.45,
	gravity: Vector2 = Vector2.ZERO,
	size: float = 2.0,
	z: int = 50
) -> void:
	var scene: Node = _scene()
	if scene == null:
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = max(amount, 1)
	p.lifetime = lifetime
	p.local_coords = false
	p.direction = direction if direction != Vector2.ZERO else Vector2.UP
	p.spread = spread if direction != Vector2.ZERO else 180.0
	p.initial_velocity_min = speed * 0.45
	p.initial_velocity_max = speed
	p.gravity = gravity
	p.damping_min = speed * 0.6
	p.damping_max = speed * 1.2
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size * 1.4
	var curve: Curve = Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	var ramp: Gradient = Gradient.new()
	ramp.set_color(0, color)
	ramp.set_color(1, Color(color.r, color.g, color.b, 0.0))
	p.color_ramp = ramp
	p.z_index = z
	p.position = position
	p.emitting = true
	# Diferido: puede llamarse mientras la escena se está montando o desmontando.
	scene.add_child.call_deferred(p)
	get_tree().create_timer(lifetime + 0.2, false).timeout.connect(p.queue_free)


## Polvo al apoyarse/aterrizar: sale hacia los lados, pegado a la superficie.
func dust(position: Vector2, up: Vector2 = Vector2.UP, strength: float = 1.0) -> void:
	var side: Vector2 = Vector2(up.y, -up.x)
	burst(position, DUST, int(4 + 6 * strength), 40.0 + 50.0 * strength, side, 25.0, 0.35, up * 30.0, 2.0)
	burst(position, DUST, int(4 + 6 * strength), 40.0 + 50.0 * strength, -side, 25.0, 0.35, up * 30.0, 2.0)


## Destello mágico morado (hechizos, inversión de gravedad, orbes de maná).
func magic(position: Vector2, amount: int = 14, speed: float = 80.0) -> void:
	burst(position, PURPLE, amount, speed, Vector2.ZERO, 180.0, 0.45, Vector2.ZERO, 2.2)
	burst(position, PURPLE_LIGHT, amount / 2, speed * 0.6, Vector2.ZERO, 180.0, 0.35, Vector2.ZERO, 1.5)


## Añade "trauma" a la cámara activa (0..1). El temblor decae solo.
func shake(amount: float) -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam != null and cam.has_method("add_trauma"):
		cam.call("add_trauma", amount)


## Pausa breve del juego para dar peso a un golpe (en segundos reales).
func hitstop(duration: float = 0.06) -> void:
	if hitstop_active:
		return
	hitstop_active = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
	hitstop_active = false


func float_text(position: Vector2, text: String, color: Color = PURPLE_LIGHT) -> void:
	var scene: Node = _scene()
	if scene == null:
		return
	var label: Label = Label.new()
	label.text = text
	label.z_index = 120
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.25))
	label.add_theme_constant_override("outline_size", 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(60, 16)
	label.position = position - Vector2(30, 16)
	scene.add_child(label)
	var t: Tween = label.create_tween().set_parallel(true)
	t.tween_property(label, "position:y", label.position.y - 18.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(label, "modulate:a", 0.0, 0.7).set_delay(0.25)
	t.chain().tween_callback(label.queue_free)
