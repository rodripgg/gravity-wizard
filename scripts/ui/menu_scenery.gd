extends Node2D
## Escenario animado del menú principal: cajas flotando y el mago
## invirtiendo su gravedad cada pocos segundos.

@export var flip_interval: float = 3.5

@onready var mage: AnimatedSprite2D = $Mage
@onready var crates: Node2D = $Crates

var time: float = 0.0
var mage_ground_y: float
var mage_up: bool = false


func _ready() -> void:
	mage_ground_y = mage.position.y
	mage.play("idle")
	var timer: Timer = Timer.new()
	timer.wait_time = flip_interval
	timer.autostart = true
	timer.timeout.connect(flip_mage)
	add_child(timer)


func _process(delta: float) -> void:
	time += delta
	for i in crates.get_child_count():
		var crate: Node2D = crates.get_child(i)
		crate.position.y = crate.get_meta("base_y", crate.position.y) + sin(time * 1.6 + i * 1.3) * 6.0
		if not crate.has_meta("base_y"):
			crate.set_meta("base_y", crate.position.y)
		crate.rotation = sin(time * 0.8 + i) * 0.15


func flip_mage() -> void:
	mage_up = not mage_up
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(mage, "rotation", PI if mage_up else 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_property(mage, "position:y", mage_ground_y - 120.0 if mage_up else mage_ground_y, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT if mage_up else Tween.EASE_IN)
