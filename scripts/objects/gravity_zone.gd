extends Area2D
## Zona de gravedad: invierte la gravedad de todo lo que entra (mago y cajas)
## y la vuelve a invertir al salir. No gasta maná.
## El generador de niveles fija `size` (en px) y coloca el nodo en la esquina
## superior izquierda de la zona.

@export var size: Vector2 = Vector2(54, 54)

const FILL: Color = Color(0.62, 0.36, 1.0, 0.16)
const EDGE: Color = Color(0.82, 0.62, 1.0, 0.55)
const CHEVRON: Color = Color(0.9, 0.78, 1.0, 0.5)

## Cuerpos que la zona ha invertido al entrar (solo esos se restauran al salir).
var inside: Dictionary = {}
var t: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 | 4  # jugador y cajas
	monitorable = false
	z_index = -1
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.shape = shape
	cs.position = size / 2.0
	add_child(cs)
	add_particles()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func add_particles() -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.amount = int(clamp(size.x * size.y / 500.0, 6, 60))
	p.lifetime = 1.6
	p.position = size / 2.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = size / 2.0
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 14.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var ramp: Gradient = Gradient.new()
	ramp.set_color(0, Color(0.85, 0.7, 1.0, 0.0))
	ramp.add_point(0.5, Color(0.85, 0.7, 1.0, 0.7))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.85, 0.7, 1.0, 0.0))
	p.color_ramp = ramp
	add_child(p)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FILL)
	# Bordes discontinuos a los lados.
	var dash: float = 6.0
	var y: float = fmod(t * 12.0, dash * 2.0) - dash * 2.0
	while y < size.y:
		var a: float = max(y, 0.0)
		var b: float = min(y + dash, size.y)
		if b > a:
			draw_line(Vector2(0.5, a), Vector2(0.5, b), EDGE, 1.0)
			draw_line(Vector2(size.x - 0.5, size.y - b), Vector2(size.x - 0.5, size.y - a), EDGE, 1.0)
		y += dash * 2.0
	# Flechas que suben y bajan: "aquí la gravedad se invierte".
	var alpha: float = 0.35 + 0.25 * sin(t * 3.0)
	var col: Color = Color(CHEVRON.r, CHEVRON.g, CHEVRON.b, alpha)
	var cx: float = size.x / 2.0
	var step: float = 54.0
	var cy: float = step / 2.0
	var up: bool = true
	while cy < size.y:
		var d: float = -1.0 if up else 1.0
		draw_polyline(PackedVector2Array([Vector2(cx - 4, cy - d * 2), Vector2(cx, cy + d * 2), Vector2(cx + 4, cy - d * 2)]), col, 1.5)
		draw_polyline(PackedVector2Array([Vector2(cx - 4, cy - d * 2 + d * 5), Vector2(cx, cy + d * 2 + d * 5), Vector2(cx + 4, cy - d * 2 + d * 5)]), col, 1.5)
		up = not up
		cy += step


func _on_body_entered(body: Node) -> void:
	if not body.has_method("zone_flip"):
		return
	if body.call("zone_flip"):
		inside[body] = true


func _on_body_exited(body: Node) -> void:
	if not inside.has(body):
		return
	inside.erase(body)
	# Al cambiar de escena también salen los cuerpos: ahí no hay que hacer nada.
	if is_queued_for_deletion() or not is_inside_tree() or not body.is_inside_tree():
		return
	if is_instance_valid(body):
		body.call("zone_flip")
