extends SceneTree
## Bot de pruebas: carga un nivel y ejecuta una secuencia de acciones
## (definida en tests/solutions.gd) simulando la entrada del jugador.
## Comprueba que el nivel se puede completar.
##
## Uso (headless):
##   godot --headless --fixed-fps 60 -s res://tests/bot_runner.gd -- 3      (nivel 3)
##   godot --headless --fixed-fps 60 -s res://tests/bot_runner.gd -- all

const Solutions = preload("res://tests/solutions.gd")
const LEVEL_PATH: String = "res://scenes/levels/Level%02d.tscn"
const MAX_LEVEL_TIME: float = 90.0

var queue: Array[int] = []
var results: Dictionary = {}
var verbose: bool = false


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for a in args:
		if a == "-v":
			verbose = true
		elif a == "all":
			for k in Solutions.LEVELS.keys():
				queue.append(int(k))
		elif a.is_valid_int():
			queue.append(int(a))
	queue.sort()
	run_next()


func run_next() -> void:
	if queue.is_empty():
		var failed: int = 0
		for k in results.keys():
			print("Nivel %02d: %s" % [k, results[k]])
			if not str(results[k]).begins_with("OK"):
				failed += 1
		print("RESULTADO: %d/%d niveles completados" % [results.size() - failed, results.size()])
		quit(1 if failed > 0 else 0)
		return

	var level: int = queue.pop_front()
	change_scene_to_file(LEVEL_PATH % level)
	var bot: Bot = Bot.new()
	bot.level = level
	bot.steps = Solutions.LEVELS.get(level, [])
	bot.verbose = verbose
	bot.finished.connect(_on_bot_finished.bind(bot))
	root.add_child.call_deferred(bot)


func _on_bot_finished(result: String, bot: Node) -> void:
	results[bot.level] = result
	bot.queue_free()
	release_all()
	run_next.call_deferred()


func release_all() -> void:
	for a in ["move_left", "move_right", "jump", "shoot", "flip_self_gravity", "aim_left", "aim_right", "aim_up", "aim_down"]:
		Input.action_release(a)


class Bot extends Node:
	signal finished(result: String)

	var level: int
	var steps: Array = []
	var verbose: bool = false
	var index: int = -1
	var step_time: float = 0.0
	var total_time: float = 0.0
	var done: bool = false
	var started: bool = false
	var scene: Node
	var player: CharacterBody2D
	var diamond: Node
	var walk_dir: float = 0.0
	var first_frame: bool = false
	var shot: bool = false
	var step_started: bool = false

	func delta_hint() -> float:
		return 1.0 / Engine.physics_ticks_per_second

	func _ready() -> void:
		process_physics_priority = -1000

	func _physics_process(delta: float) -> void:
		if done:
			return

		if not started:
			scene = get_tree().current_scene
			if scene == null or not scene.has_node("Player"):
				return
			player = scene.get_node("Player")
			diamond = scene.find_child("Diamond", true, false)
			started = true
			next_step()
			return

		total_time += delta
		step_time += delta

		if diamond != null and is_instance_valid(diamond) and diamond.get("collected"):
			finish("OK (%.1fs)" % total_time)
			return

		if player.get("is_dead"):
			finish("FALLO: murió en el paso %d %s en %s" % [index, str(current()), player.global_position.round()])
			return

		if total_time > MAX_LEVEL_TIME:
			finish("FALLO: tiempo agotado en paso %d %s en %s" % [index, str(current()), player.global_position.round()])
			return

		if index >= steps.size():
			if step_time > 3.0:
				finish("FALLO: pasos agotados sin llegar al diamante; jugador en %s" % player.global_position.round())
			return

		for a in ["move_left", "move_right", "aim_left", "aim_right", "aim_up", "aim_down"]:
			Input.action_release(a)
		first_frame = not step_started
		step_started = true
		if run_step(current()):
			next_step()

	func current() -> Array:
		return steps[index] if index >= 0 and index < steps.size() else []

	func finish(result: String) -> void:
		done = true
		finished.emit(result)

	func next_step() -> void:
		release_moves()
		index += 1
		step_time = 0.0
		walk_dir = 2.0
		step_started = false
		shot = false
		if verbose:
			print("  [%02d] t=%.2f pos=%s mana=%s paso %d %s" % [level, total_time, player.global_position.round(), player.get("current_mana"), index, str(current())])

	func release_moves() -> void:
		for a in ["move_left", "move_right", "jump", "shoot", "flip_self_gravity", "aim_left", "aim_right", "aim_up", "aim_down"]:
			Input.action_release(a)

	func target_pos(t) -> Vector2:
		if t is String:
			var n: Node2D = scene.get_node(t)
			return n.global_position
		return t

	# Devuelve true cuando el paso terminó.
	func run_step(s: Array) -> bool:
		var cmd: String = s[0]
		match cmd:
			"wait":
				return step_time >= float(s[1])
			"walk":
				var dx: float = float(s[1]) - player.global_position.x
				if walk_dir > 1.0:
					walk_dir = sign(dx)
				if sign(dx) != walk_dir or abs(dx) < 4.0 or step_time > 10.0:
					walk_dir = 0.0
				if walk_dir == 0.0:
					return abs(player.velocity.x) < 5.0
				Input.action_press("move_right" if walk_dir > 0 else "move_left")
				return false
			"right", "left":
				Input.action_press("move_" + cmd)
				return step_time >= float(s[1])
			"jump":
				# ["jump"] o ["jump", "right"/"left", segundos]
				if s.size() > 1:
					Input.action_press("move_" + str(s[1]))
				if first_frame:
					Input.action_press("jump")
				return step_time >= (float(s[2]) if s.size() > 2 else 0.05)
			"land":
				return (step_time > 0.1 and player.is_on_floor()) or step_time > 4.0
			"flip":
				if first_frame:
					Input.action_press("flip_self_gravity")
				return step_time >= 0.05
			"flip_move":
				# ["flip_move", "right"/"left", segundos]: invierte y se mueve
				Input.action_press("move_" + str(s[1]))
				if first_frame:
					Input.action_press("flip_self_gravity")
				return step_time >= float(s[2])
			"shoot":
				# ["shoot", Vector2 o "Ruta/Al/Nodo"]
				var origin: Vector2 = player.get_node("SpellPivot/SpellOrigin").global_position
				var dir: Vector2 = (target_pos(s[1]) - origin).normalized()
				press_aim(dir)
				if step_time > 0.03 and not shot:
					shot = true
					Input.action_press("shoot")
				return step_time >= 0.45
			"collisions":
				Input.action_press("move_right")
				for i in player.get_slide_collision_count():
					var c: KinematicCollision2D = player.get_slide_collision(i)
					print("    choque con ", c.get_collider(), " normal=", c.get_normal(), " pos=", c.get_position(), " player=", player.global_position)
				return step_time > float(s[1]) if s.size() > 1 else step_time > 0.1
			"print":
				# ["print", "Ruta/Nodo", "propiedad"] (depuración)
				var n: Node = scene.get_node(s[1])
				print("    ", s[1], ".", s[2], " = ", n.get(s[2]))
				return true
		push_error("Comando desconocido: " + cmd)
		return true

	func press_aim(dir: Vector2) -> void:
		Input.action_press("aim_right", max(dir.x, 0.0))
		Input.action_press("aim_left", max(-dir.x, 0.0))
		Input.action_press("aim_down", max(dir.y, 0.0))
		Input.action_press("aim_up", max(-dir.y, 0.0))
