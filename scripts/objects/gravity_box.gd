extends CharacterBody2D

@export_category("Gravity")
@export var gravity_force: float = 900.0
@export var max_fall_speed: float = 600.0
@export var starts_floating: bool = false
## Tipo de caja: normal, de plomo (no se empuja, rompe bloques frágiles) o
## ligera (cae hacia arriba, no aplasta y el pulso la lanza lejos).
@export_enum("Normal", "Pesada", "Ligera") var weight: int = 0

@export_category("Push")
@export var push_speed: float = 90.0
@export var push_acceleration: float = 900.0
@export var friction: float = 1200.0

@export_category("Crush")
## Velocidad de caída mínima para que la caja aplaste al mago.
@export var crush_speed: float = 110.0

@onready var visuals: Node2D = $Visuals

var gravity_dir: Vector2 = Vector2.DOWN
var gravity_enabled: bool = true
var push_input: float = 0.0
var was_on_floor: bool = true
var squash_tween: Tween
## Tras un pulso, la caja se desliza sin rozamiento durante este tiempo.
var knock_timer: float = 0.0

const WEIGHT_NORMAL: int = 0
const WEIGHT_HEAVY: int = 1
const WEIGHT_LIGHT: int = 2
## Velocidad mínima de impacto para que la caja de plomo rompa un bloque frágil.
const BREAK_SPEED: float = 140.0
const PULSE_SPEED: float = 230.0


func _ready() -> void:
	add_to_group("gravity_boxes")
	gravity_enabled = not starts_floating
	apply_weight()

	if starts_floating:
		velocity = Vector2.ZERO


func apply_weight() -> void:
	var sprite: Sprite2D = get_node_or_null("Visuals/Sprite2D")
	match weight:
		WEIGHT_HEAVY:
			gravity_force = 1150.0
			max_fall_speed = 720.0
			if sprite != null:
				sprite.region_enabled = false
				sprite.texture = load("res://assets/sprites/objects/heavy_box.png")
		WEIGHT_LIGHT:
			gravity_force = 420.0
			max_fall_speed = 260.0
			push_speed = 120.0
			gravity_dir = Vector2.UP
			if sprite != null:
				sprite.region_enabled = false
				sprite.texture = load("res://assets/sprites/objects/light_box.png")


func _physics_process(delta: float) -> void:
	up_direction = -gravity_dir

	if gravity_enabled:
		handle_push(delta)
		handle_gravity(delta)
	else:
		velocity = Vector2.ZERO

	var fall_speed: float = velocity.dot(gravity_dir)
	move_and_slide()
	check_crush(fall_speed)
	check_break(fall_speed)
	check_landing(fall_speed)

	push_input = 0.0
	knock_timer = max(knock_timer - delta, 0.0)


## La caja de plomo rompe los bloques frágiles sobre los que cae.
func check_break(fall_speed: float) -> void:
	if weight != WEIGHT_HEAVY or fall_speed < BREAK_SPEED:
		return
	var broke: bool = false
	for i in get_slide_collision_count():
		var c: KinematicCollision2D = get_slide_collision(i)
		var body: Object = c.get_collider()
		if body == null or not body.is_in_group("fragile"):
			continue
		if c.get_normal().dot(-gravity_dir) < 0.7:
			continue
		body.call("break_block")
		broke = true
	if broke:
		# Sigue cayendo: el bloque ya no está.
		velocity = gravity_dir * fall_speed * 0.6


## Si la caja cae sobre el mago (en la dirección de su gravedad), lo aplasta.
func check_crush(fall_speed: float) -> void:
	if weight == WEIGHT_LIGHT or fall_speed < crush_speed:
		return
	for i in get_slide_collision_count():
		var c: KinematicCollision2D = get_slide_collision(i)
		var body: Object = c.get_collider()
		if body == null or not body.is_in_group("player"):
			continue
		# La normal apunta desde el mago hacia la caja: contraria a la gravedad de la caja.
		if c.get_normal().dot(-gravity_dir) < 0.7:
			continue
		if body.has_method("crush"):
			body.call("crush", global_position)
		elif body.has_method("die"):
			body.call("die", global_position)


func check_landing(fall_speed: float) -> void:
	var on_floor: bool = is_on_floor()
	if on_floor and not was_on_floor and fall_speed > 120.0:
		var strength: float = clamp(fall_speed / 450.0, 0.3, 1.3)
		FX.dust(global_position + gravity_dir * 8.0, -gravity_dir, strength)
		FX.shake(0.12 + 0.2 * strength)
		Game.play_sfx("button", 0.15)
		play_squash(Vector2(1.0 + 0.25 * strength, 1.0 - 0.25 * strength))
	was_on_floor = on_floor


func play_squash(amount: Vector2) -> void:
	if squash_tween != null:
		squash_tween.kill()
	visuals.scale = amount
	squash_tween = create_tween()
	squash_tween.tween_property(visuals, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func handle_push(delta: float) -> void:
	if knock_timer > 0.0:
		return
	if push_input != 0.0:
		velocity.x = move_toward(
			velocity.x,
			push_input * push_speed,
			push_acceleration * delta
		)
	else:
		velocity.x = move_toward(
			velocity.x,
			0.0,
			friction * delta
		)


func handle_gravity(delta: float) -> void:
	velocity += gravity_dir * gravity_force * delta
	velocity = limit_velocity_by_gravity(velocity)


func limit_velocity_by_gravity(current_velocity: Vector2) -> Vector2:
	var vertical_speed: float = current_velocity.dot(gravity_dir)

	if vertical_speed > max_fall_speed:
		current_velocity -= gravity_dir * (vertical_speed - max_fall_speed)

	return current_velocity


func push_from_player(direction: float) -> void:
	if not gravity_enabled or weight == WEIGHT_HEAVY:
		return

	if direction == 0.0:
		return

	push_input = sign(direction)


func apply_gravity_spell() -> void:
	FX.magic(global_position, 12, 70.0)
	play_squash(Vector2(0.75, 1.25))
	if not gravity_enabled:
		activate_gravity()
		return

	invert_gravity()


func activate_gravity() -> void:
	gravity_enabled = true
	gravity_dir = Vector2.UP if weight == WEIGHT_LIGHT else Vector2.DOWN
	velocity = Vector2.ZERO
	up_direction = -gravity_dir


func invert_gravity() -> void:
	gravity_dir *= -1.0
	velocity.y = 0.0
	up_direction = -gravity_dir


func launch(launch_velocity: Vector2) -> void:
	if not gravity_enabled:
		return

	velocity = velocity.slide(launch_velocity.normalized()) + launch_velocity


## Pulso gravitatorio del mago: empuja la caja en horizontal (la de plomo no se mueve).
func pulse_push(direction: float) -> void:
	if not gravity_enabled:
		return
	if weight == WEIGHT_HEAVY:
		play_squash(Vector2(1.1, 0.9))
		return
	var speed: float = PULSE_SPEED * (1.7 if weight == WEIGHT_LIGHT else 1.0)
	velocity.x = direction * speed
	knock_timer = 0.35
	play_squash(Vector2(0.8, 1.2))


## Zona de gravedad: invierte la caja al entrar y al salir.
func zone_flip() -> bool:
	if not gravity_enabled:
		return false
	invert_gravity()
	return true


func is_box_button_weight() -> bool:
	return true
