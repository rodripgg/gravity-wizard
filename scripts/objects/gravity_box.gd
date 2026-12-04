extends CharacterBody2D

@export_category("Gravity")
@export var gravity_force: float = 900.0
@export var max_fall_speed: float = 600.0
@export var starts_floating: bool = false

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


func _ready() -> void:
	gravity_enabled = not starts_floating
	
	if starts_floating:
		velocity = Vector2.ZERO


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
	check_landing(fall_speed)

	push_input = 0.0


## Si la caja cae sobre el mago (en la dirección de su gravedad), lo aplasta.
func check_crush(fall_speed: float) -> void:
	if fall_speed < crush_speed:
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
	if not gravity_enabled:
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
	gravity_dir = Vector2.DOWN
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


func is_box_button_weight() -> bool:
	return true
