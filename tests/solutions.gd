extends RefCounted
## Soluciones de referencia para el bot de pruebas (tests/bot_runner.gd).
## Comandos:
##   ["walk", x]                     camina hasta la coordenada x
##   ["right"/"left", seg]           mantiene la dirección
##   ["jump"] / ["jump", dir, seg]   salta (opcionalmente moviéndose)
##   ["land"]                        espera a tocar suelo
##   ["flip"]                        invierte la gravedad propia
##   ["flip_move", dir, seg]         invierte y se mueve
##   ["shoot", objetivo]             dispara el hechizo a un Vector2 o a la ruta de un nodo
##   ["wait", seg]

const LEVELS: Dictionary = {
	1: [
		["walk", 470], ["jump", "right", 0.9], ["land"], ["walk", 600],
		["shoot", "Objects/GravityBox4"], ["wait", 1.0], ["walk", 1006],
	],
	2: [
		["walk", 20], ["jump", "right", 0.3], ["land"], ["walk", 75], ["jump", "right", 0.62], ["land"],
		["walk", 190], ["jump", "right", 0.62], ["land"], ["walk", 305], ["jump", "right", 0.62], ["land"],
		["walk", 420], ["jump", "right", 0.62], ["land"], ["walk", 535], ["jump", "right", 0.62], ["land"],
		["walk", 650], ["jump", "right", 0.6], ["land"], ["walk", 863],
	],
	3: [
		["walk", 200], ["flip"], ["land"], ["walk", 585], ["flip"], ["land"], ["walk", 639],
	],
	4: [
		["walk", 140], ["jump", "right", 0.5], ["land"], ["walk", 220],
		["shoot", "Objects/GravityBox"], ["wait", 1.0], ["walk", 693],
	],
	5: [
		["shoot", "Interactables/Lever2"], ["wait", 0.5], ["walk", 380], ["jump", "right", 0.5], ["land"],
		["walk", 490], ["shoot", "Interactables/Lever"], ["wait", 0.5], ["walk", 735],
		["shoot", "Interactables/Lever"], ["wait", 0.5], ["walk", 819],
	],
	6: [
		["walk", 171], ["flip"], ["land"], ["walk", 531], ["flip"], ["land"], ["walk", 945],
	],
	7: [
		["walk", 225], ["right", 1.2], ["land"], ["walk", 459], ["flip"], ["land"],
		["walk", 590], ["right", 1.2], ["land"], ["walk", 1035], ["flip"], ["land"], ["walk", 1089],
	],
	8: [
		["walk", 153], ["flip"], ["land"], ["walk", 387], ["flip"], ["land"], ["walk", 440],
		["jump", "right", 0.6], ["land"], ["walk", 600], ["flip"], ["land"], ["walk", 783], ["flip"], ["land"], ["walk", 1017],
	],
	9: [
		["walk", 120], ["jump", "right", 0.5], ["land"], ["walk", 316], ["jump", "right", 0.35], ["land"],
		["walk", 478], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["walk", 819],
	],
	10: [
		["shoot", "Objects/GravityBox"], ["wait", 0.8], ["flip"], ["land"], ["walk", 838],
		["shoot", "Objects/GravityBox"], ["wait", 1.0], ["flip"], ["land"], ["walk", 963],
	],
	11: [
		["flip"], ["land"], ["walk", 130], ["jump", "right", 0.9], ["land"], ["walk", 400], ["land"],
		["walk", 320], ["jump", "left", 0.9], ["land"], ["walk", 60], ["land"],
		["walk", 130], ["jump", "right", 0.9], ["land"], ["walk", 400], ["land"],
		["walk", 320], ["jump", "left", 0.9], ["land"], ["walk", 60], ["land"],
		["walk", 279], ["flip"], ["land"], ["walk", 387],
	],
	12: [
		["shoot", "Interactables/Lever"], ["wait", 0.5], ["flip"], ["land"], ["walk", 470], ["walk", 300],
		["flip"], ["land"], ["walk", 680], ["shoot", "Objects/GravityBox"], ["wait", 1.2],
		["shoot", "Objects/GravityBox"], ["wait", 1.2], ["walk", 1017],
	],
	13: [
		["walk", 350], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 621], ["right", 0.5], ["land"],
		["walk", 725], ["jump", "right", 0.35], ["flip_move", "right", 0.7], ["land"],
		["walk", 925], ["jump", "right", 0.9], ["land"], ["walk", 1089], ["flip"], ["land"], ["walk", 1107],
	],
	14: [
		["walk", 370], ["shoot", "Objects/GravityBox"], ["wait", 1.2], ["flip"], ["land"], ["walk", 600],
		["flip"], ["land"], ["walk", 700], ["walk", 387], ["land"], ["walk", 425], ["flip"], ["land"],
		["walk", 790], ["flip"], ["land"], ["walk", 999],
	],
	15: [
		["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 315], ["right", 0.4], ["land"], ["walk", 395],
		["jump", "right", 0.45], ["flip_move", "right", 0.6], ["land"], ["walk", 600], ["right", 1.2], ["land"],
		["walk", 950], ["flip"], ["land"], ["walk", 1072], ["shoot", "Objects/GravityBox"], ["wait", 1.2], ["walk", 1395],
	],
}
