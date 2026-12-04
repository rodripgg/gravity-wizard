extends Node
## Autoload "Game": música, efectos de sonido, ajustes y progreso guardado.
## Se mantiene entre escenas, así que la música no se corta al cambiar de nivel.

const SETTINGS_PATH: String = "user://settings.cfg"
const SAVE_PATH: String = "user://save.cfg"
## Desde este nivel el mago tiene el pulso gravitatorio.
const PULSE_LEVEL: int = 21
const LEVEL_PATH_FORMAT: String = "res://scenes/levels/Level%02d.tscn"
const MAIN_MENU_PATH: String = "res://scenes/ui/MainMenu.tscn"

const MUSIC: Dictionary = {
	"menu": preload("res://assets/audio/music/menu_theme.wav"),
	"level": preload("res://assets/audio/music/level_theme.wav"),
}

const SFX: Dictionary = {
	"jump": preload("res://assets/audio/sfx/jump.wav"),
	"cast": preload("res://assets/audio/sfx/cast.wav"),
	"flip": preload("res://assets/audio/sfx/flip.wav"),
	"death": preload("res://assets/audio/sfx/death.wav"),
	"collect": preload("res://assets/audio/sfx/collect.wav"),
	"button": preload("res://assets/audio/sfx/button.wav"),
	"lever": preload("res://assets/audio/sfx/lever.wav"),
	"key": preload("res://assets/audio/sfx/key.wav"),
	"unlock": preload("res://assets/audio/sfx/unlock.wav"),
	"spring": preload("res://assets/audio/sfx/spring.wav"),
	"mana": preload("res://assets/audio/sfx/mana.wav"),
	"mechanism": preload("res://assets/audio/sfx/mechanism.wav"),
	"no_mana": preload("res://assets/audio/sfx/no_mana.wav"),
	"ui": preload("res://assets/audio/sfx/ui.wav"),
}

const SFX_VOICES: int = 8

var music_volume: float = 0.7
var sfx_volume: float = 0.8
var unlocked_level: int = 1
## true cuando el jugador está usando la pantalla táctil (lo activa TouchControls).
var touch_mode: bool = false
## Momento (ms) del último toque. Sirve para ignorar los eventos de ratón que los
## navegadores móviles generan a partir de los toques.
var last_touch_msec: int = -100000

var rotate_overlay: CanvasLayer
var paused_by_rotation: bool = false

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var next_voice: int = 0
var current_music: String = ""
var level_count_cache: int = -1

## Monedas secretas encontradas: { número de nivel: true }.
var secrets: Dictionary = {}
## Punto de control activo: {level, position, gravity, mana, collected}. Vacío = ninguno.
var checkpoint: Dictionary = {}
## Rutas (relativas al nivel) de los objetos recogidos en el intento actual.
var level_collected: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	touch_mode = is_mobile_device() or DisplayServer.is_touchscreen_available()
	build_rotate_overlay()
	get_viewport().size_changed.connect(check_orientation)
	check_orientation()

	music_player = AudioStreamPlayer.new()
	music_player.bus = &"Music"
	add_child(music_player)

	for i in SFX_VOICES:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		sfx_players.append(p)

	load_settings()
	load_progress()
	apply_volumes()


# ------------------------------------------------------------------ audio
func play_music(track: String) -> void:
	if current_music == track and music_player.playing:
		return

	current_music = track
	music_player.stream = MUSIC.get(track)
	music_player.play()


func stop_music() -> void:
	current_music = ""
	music_player.stop()


func play_sfx(sfx_name: String, pitch_variation: float = 0.05) -> void:
	var stream: AudioStream = SFX.get(sfx_name)

	if stream == null:
		push_warning("SFX desconocido: " + sfx_name)
		return

	var p: AudioStreamPlayer = sfx_players[next_voice]
	next_voice = (next_voice + 1) % SFX_VOICES
	p.stream = stream
	p.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	p.play()


func set_music_volume(value: float) -> void:
	music_volume = clamp(value, 0.0, 1.0)
	apply_volumes()
	save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clamp(value, 0.0, 1.0)
	apply_volumes()
	save_settings()


func apply_volumes() -> void:
	set_bus_volume(&"Music", music_volume)
	set_bus_volume(&"SFX", sfx_volume)


func set_bus_volume(bus_name: StringName, value: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)

	if index < 0:
		return

	AudioServer.set_bus_mute(index, value <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(max(value, 0.001)))


# ------------------------------------------------------------------ niveles y progreso
func level_count() -> int:
	if level_count_cache < 0:
		level_count_cache = 0
		while ResourceLoader.exists(LEVEL_PATH_FORMAT % (level_count_cache + 1)):
			level_count_cache += 1

	return level_count_cache


func level_path(number: int) -> String:
	return LEVEL_PATH_FORMAT % number


func goto_level(number: int) -> void:
	get_tree().paused = false
	clear_checkpoint()
	request_fullscreen()  # por si el jugador salió de la pantalla completa
	get_tree().change_scene_to_file(level_path(number))


func goto_main_menu() -> void:
	get_tree().paused = false
	clear_checkpoint()
	get_tree().change_scene_to_file(MAIN_MENU_PATH)


func complete_level(number: int) -> void:
	clear_checkpoint()
	if number <= 0:
		return

	if number + 1 > unlocked_level:
		unlocked_level = min(number + 1, level_count())
		save_progress()


func reset_progress() -> void:
	unlocked_level = 1
	secrets.clear()
	save_progress()


# ------------------------------------------------------------------ secretos
func collect_secret(level: int) -> void:
	if level <= 0 or secrets.has(level):
		return
	secrets[level] = true
	save_progress()


func has_secret(level: int) -> bool:
	return secrets.has(level)


func secret_count() -> int:
	return secrets.size()


# ------------------------------------------------------------------ puntos de control
## Anota un objeto recogido (llave, orbe...) para restaurarlo al volver a un punto de control.
func note_collected(node: Node) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or not scene.is_ancestor_of(node):
		return
	var path: String = str(scene.get_path_to(node))
	if not level_collected.has(path):
		level_collected.append(path)


func set_checkpoint(level: int, position: Vector2, gravity: Vector2, mana: float) -> void:
	checkpoint = {
		"level": level,
		"position": position,
		"gravity": gravity,
		"mana": mana,
		"collected": level_collected.duplicate(),
	}


func clear_checkpoint() -> void:
	checkpoint = {}
	level_collected.clear()


## Reinicia el nivel desde el principio (descarta el punto de control).
func restart_level_from_start() -> void:
	clear_checkpoint()
	get_tree().paused = false
	get_tree().reload_current_scene()


# ------------------------------------------------------------------ guardado
func load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()

	if cfg.load(SETTINGS_PATH) != OK:
		return

	music_volume = float(cfg.get_value("audio", "music", music_volume))
	sfx_volume = float(cfg.get_value("audio", "sfx", sfx_volume))


func save_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.save(SETTINGS_PATH)


func load_progress() -> void:
	var cfg: ConfigFile = ConfigFile.new()

	if cfg.load(SAVE_PATH) != OK:
		return

	unlocked_level = int(cfg.get_value("progress", "unlocked_level", 1))
	secrets.clear()
	for n in cfg.get_value("progress", "secrets", []):
		secrets[int(n)] = true


func save_progress() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	cfg.set_value("progress", "secrets", secrets.keys())
	cfg.save(SAVE_PATH)


func _input(event: InputEvent) -> void:
	# Cualquier toque activa el modo táctil (también en el menú).
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		last_touch_msec = Time.get_ticks_msec()
		if not touch_mode:
			touch_mode = true
			check_orientation()


## Un ratón real solo desactiva el modo táctil en escritorio y si no ha habido
## toques recientes.
func is_real_mouse_event(event: InputEvent) -> bool:
	if is_mobile_device():
		return false
	if not (event is InputEventMouseButton or event is InputEventMouseMotion):
		return false
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return false
	if Time.get_ticks_msec() - last_touch_msec < 1500:
		return false
	if event is InputEventMouseMotion and event.relative.length() < 2.0:
		return false
	return true


func is_mobile_device() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


# ------------------------------------------------------------ pantalla

## Pone el juego a pantalla completa e intenta bloquear la orientación horizontal.
## En la web debe llamarse justo después de una pulsación del jugador.
func request_fullscreen() -> void:
	if not (touch_mode or is_mobile_device()):
		return
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""
			(function () {
				var el = document.documentElement;
				var lock = function () {
					if (screen.orientation && screen.orientation.lock) {
						screen.orientation.lock('landscape').catch(function () {});
					}
				};
				if (!document.fullscreenElement && el.requestFullscreen) {
					el.requestFullscreen({ navigationUI: 'hide' }).then(lock).catch(lock);
				} else {
					lock();
				}
			})();
		""", true)


func build_rotate_overlay() -> void:
	rotate_overlay = CanvasLayer.new()
	rotate_overlay.layer = 128
	rotate_overlay.visible = false
	add_child(rotate_overlay)

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.07, 0.03, 0.14)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	rotate_overlay.add_child(bg)

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 24)
	bg.add_child(box)

	var icon: TextureRect = TextureRect.new()
	icon.texture = load("res://assets/sprites/ui/rotate_device.png")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(420, 420)
	box.add_child(icon)

	var label: Label = Label.new()
	label.text = "Gira el dispositivo\npara jugar en horizontal"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 84)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
	box.add_child(label)


## En móviles, si la pantalla está en vertical, tapa el juego y lo pausa.
func check_orientation() -> void:
	if rotate_overlay == null:
		return
	var size: Vector2i = DisplayServer.window_get_size()
	var portrait: bool = (touch_mode or is_mobile_device()) and size.y > size.x
	if portrait == rotate_overlay.visible:
		return

	rotate_overlay.visible = portrait
	if portrait:
		paused_by_rotation = not get_tree().paused
		get_tree().paused = true
	elif paused_by_rotation:
		paused_by_rotation = false
		get_tree().paused = false
