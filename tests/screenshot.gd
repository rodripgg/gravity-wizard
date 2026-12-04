extends SceneTree
## Captura de pantalla de un nivel (depuración).
## Uso: xvfb-run godot --rendering-driver opengl3 -s res://tests/screenshot.gd -- NIVEL salida.png [touch] [x,y]

var frames: int = 0
var out: String
var teleport: Vector2 = Vector2.INF
var touch: bool = false
var level_path: String


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var level: int = int(args[0])
	out = args[1]
	for a in args.slice(2):
		if a == "touch":
			touch = true
		elif "," in a:
			var p: PackedStringArray = a.split(",")
			teleport = Vector2(float(p[0]), float(p[1]))
	level_path = "res://scenes/levels/Level%02d.tscn" % level


func _process(_delta: float) -> bool:
	frames += 1
	if frames == 2:
		root.get_node("Game").set("touch_mode", touch)
		change_scene_to_file(level_path)
	if frames == 8 and teleport != Vector2.INF and current_scene:
		current_scene.get_node("Player").global_position = teleport
		current_scene.get_node("Player/Camera2D").reset_smoothing()
	if frames == 150:
		var img: Image = root.get_texture().get_image()
		img.save_png(out)
		quit()
	return false
