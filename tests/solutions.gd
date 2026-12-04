extends RefCounted
## Soluciones de referencia para el bot de pruebas (tests/bot_runner.gd).
## Comandos:
##   ["walk", x]                     camina hasta la coordenada x
##   ["right"/"left", seg]           mantiene la dirección
##   ["jump"] / ["jump", dir, seg]   salta (opcionalmente moviéndose)
##   ["land"]                        espera a tocar suelo
##   ["flip"]                        invierte la gravedad propia
##   ["flip_move", dir, seg]         invierte y se mueve
##   ["pulse"] / ["pulse", dir, seg] pulso gravitatorio (opcionalmente moviéndose)
##   ["shoot", objetivo]             dispara el hechizo a un Vector2 o a la ruta de un nodo
##   ["wait", seg]
##   ["wait_box", ruta, y]           espera a que una caja suba por encima de y
##   ["until_y", y]                  espera a que el jugador suba por encima de y
##   ["kill"]                        mata al jugador y sigue desde el punto de control
##
## LEVELS: solución principal. SECRETS: ruta que además recoge la moneda secreta.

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
		["walk", 255], ["flip"], ["land"], ["walk", 545], ["flip_move", "right", 0.25], ["land"],
		["walk", 688], ["flip"], ["land"], ["walk", 940], ["flip"], ["land"],
		["walk", 1030], ["jump", "right", 0.4], ["land"], ["walk", 1305],
	],
	4: [
		["walk", 150], ["shoot", "Objects/GravityBox3"], ["wait", 1.2], ["walk", 470], ["jump", "right", 0.4], ["land"],
		["walk", 525], ["jump", "right", 0.5], ["land"], ["walk", 650], ["shoot", "Objects/GravityBox"], ["wait", 1.2],
		["walk", 900], ["shoot", "Objects/GravityBox2"], ["wait", 1.2], ["jump", "right", 0.5], ["walk", 1017], ["land"],
		["jump", "right", 0.9], ["land"], ["walk", 1431],
	],
	5: [
		["walk", 140], ["shoot", "Interactables/Lever3"], ["wait", 0.6], ["walk", 340], ["jump", "right", 0.6], ["land"],
		["walk", 495], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 783], ["shoot", "Interactables/Lever"], ["wait", 0.8],
		["walk", 860], ["flip"], ["land"], ["walk", 1050], ["shoot", "Interactables/Lever2"], ["wait", 0.6],
		["flip"], ["land"], ["walk", 1280], ["jump", "right", 0.6], ["land"], ["walk", 1420],
		["jump", "right", 0.5], ["land"], ["walk", 1593],
	],
	6: [
		["walk", 200], ["walk", 225], ["land"], ["walk", 295], ["flip"], ["land"],
		["walk", 495], ["flip"], ["land"], ["walk", 650], ["flip"], ["land"],
		["walk", 925], ["land"], ["walk", 1010], ["flip"], ["land"], ["walk", 1359],
	],
	7: [
		["walk", 189], ["walk", 240], ["land"], ["walk", 387], ["walk", 470], ["land"],
		["walk", 495], ["walk", 380], ["land"], ["walk", 333], ["walk", 440], ["land"],
		["walk", 495], ["jump", "right", 0.5], ["land"], ["walk", 655], ["wait_box", "Objects/GravityBox", 165], ["walk", 780],
		["wait_box", "Objects/GravityBox2", 165], ["walk", 870], ["walk", 935], ["walk", 990], ["land"], ["walk", 1017],
	],
	8: [
		["walk", 140], ["jump", "up", 0.5], ["land"], ["walk", 230], ["flip"], ["land"],
		["walk", 470], ["flip"], ["land"], ["walk", 490], ["jump", "right", 0.5], ["land"],
		["walk", 580], ["jump", "right", 0.2], ["land"], ["walk", 630], ["flip"], ["land"],
		["walk", 1088], ["flip"], ["land"], ["walk", 1160], ["walk", 1260], ["shoot", "Objects/GravityBox"],
		["wait", 1.2], ["walk", 1345], ["flip"], ["land"], ["walk", 1720],
	],
	9: [
		["walk", 300], ["walk", 470], ["jump", "right", 0.4], ["land"], ["walk", 690], ["land"],
		["walk", 780], ["walk", 800], ["walk", 940], ["shoot", "Objects/GravityBox2"], ["wait", 1.2], ["walk", 1300],
		["jump", "right", 0.5], ["walk", 1425], ["land"], ["walk", 1425], ["jump", "right", 0.5], ["land"],
		["walk", 1557],
	],
	10: [
		["shoot", "Objects/GravityBox"], ["wait", 1.0], ["walk", 125], ["flip"], ["land"], ["walk", 600],
		["wait", 0.3], ["shoot", "Objects/GravityBox"], ["wait", 1.2], ["walk", 690], ["flip"], ["land"],
		["walk", 760], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["walk", 780], ["flip"], ["land"],
		["walk", 1250], ["flip"], ["land"], ["walk", 1665],
	],
	11: [
		["walk", 230], ["flip"], ["land"], ["walk", 120], ["land"], ["walk", 340],
		["land"], ["walk", 400], ["walk", 110], ["land"], ["walk", 300], ["walk", 335],
		["walk", 300], ["land"], ["walk", 142], ["until_y", 370], ["walk", 200], ["land"],
		["walk", 63],
	],
	12: [
		["walk", 100], ["shoot", "Interactables/Lever"], ["wait", 0.8], ["walk", 470], ["walk", 500], ["flip"],
		["land"], ["walk", 760], ["flip"], ["land"], ["walk", 1000], ["walk", 1060],
		["jump", "right", 0.5], ["land"], ["walk", 1268], ["wait", 0.8], ["walk", 1400], ["flip"],
		["land"], ["walk", 1660], ["flip"], ["land"], ["walk", 1719],
	],
	13: [
		["walk", 100], ["shoot", "Interactables/Lever2"], ["wait", 0.6], ["walk", 330], ["shoot", "Interactables/Lever2"], ["wait", 0.6],
		["walk", 630], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["flip"], ["land"], ["walk", 855],
		["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 1100], ["flip"], ["land"], ["walk", 1160],
		["walk", 1285], ["wait_box", "Objects/GravityBox", 300], ["walk", 1395], ["wait_box", "Objects/GravityBox2", 300], ["walk", 1530], ["walk", 1560],
		["shoot", "Interactables/Lever3"], ["wait", 0.6], ["walk", 1770], ["shoot", "Interactables/Lever3"], ["wait", 0.6], ["walk", 2061],
	],
	14: [
		["walk", 441], ["walk", 666], ["flip"], ["land"], ["walk", 893], ["flip"],
		["land"], ["walk", 1000], ["flip"], ["land"], ["walk", 1197], ["walk", 1000],
		["flip"], ["land"], ["walk", 893], ["flip"], ["land"], ["walk", 666],
		["flip"], ["land"], ["walk", 1359],
	],
	15: [
		["walk", 100], ["shoot", "Interactables/Lever2"], ["wait", 0.6], ["walk", 400], ["walk", 600], ["wait", 0.8],
		["walk", 745], ["walk", 690], ["land"], ["walk", 675], ["walk", 625], ["wait_box", "Objects/GravityBox", 570],
		["walk", 500], ["wait_box", "Objects/GravityBox2", 570], ["walk", 400], ["walk", 99], ["flip"], ["land"],
		["walk", 245], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 495], ["shoot", "Interactables/Lever"], ["wait", 0.6],
		["walk", 760], ["flip"], ["land"], ["walk", 873], ["walk", 1071], ["flip"],
		["land"], ["walk", 990], ["flip"], ["land"], ["walk", 820], ["flip"],
		["land"], ["walk", 515], ["flip"], ["land"], ["walk", 153],
	],
	16: [
		["walk", 150], ["walk", 400], ["land"], ["walk", 440], ["walk", 520], ["land"],
		["walk", 640], ["wait", 0.5], ["walk", 680], ["land"], ["walk", 880], ["walk", 1020],
		["jump", "right", 0.6], ["land"], ["walk", 1300], ["land"], ["walk", 1413],
	],
	17: [
		["walk", 160], ["land"], ["flip"], ["land"], ["walk", 700], ["flip"],
		["land"], ["walk", 790], ["shoot", "Objects/GravityBox"], ["wait", 1.2], ["walk", 870], ["land"],
		["flip"], ["land"], ["walk", 983], ["wait", 0.8], ["walk", 1060], ["wait", 0.4],
		["walk", 1190], ["flip"], ["land"], ["walk", 1240], ["jump", "right", 0.4], ["land"],
		["flip"], ["land"], ["walk", 1530], ["jump", "right", 0.6], ["land"], ["walk", 1855],
		["flip"], ["land"], ["walk", 1917],
	],
	18: [
		["walk", 120], ["wait", 1.2], ["walk", 290], ["wait_box", "Objects/GravityBox2", 552], ["walk", 580], ["wait", 1.2],
		["walk", 400], ["wait_box", "Objects/GravityBox", 336], ["walk", 200], ["wait", 1.2], ["walk", 260], ["shoot", "Interactables/Lever"],
		["wait", 0.6], ["walk", 729],
	],
	19: [
		["walk", 80], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["walk", 480], ["shoot", "Objects/GravityBox3"], ["wait", 1.2],
		["walk", 790], ["flip"], ["land"], ["shoot", "Objects/GravityBox"], ["wait", 1.0], ["shoot", "Objects/GravityBox"],
		["wait", 1.5], ["flip"], ["land"], ["walk", 855], ["land"], ["walk", 1062],
		["jump", "up", 0.3], ["right", 0.4], ["land"], ["walk", 1269],
	],
	20: [
		["walk", 80], ["shoot", "Objects/GravityBox"], ["wait", 1.0], ["shoot", "Objects/GravityBox"], ["wait", 1.5], ["walk", 225],
		["land"], ["walk", 720], ["shoot", "Objects/GravityBox3"], ["wait", 1.5], ["walk", 830], ["wait", 1.4],
		["walk", 950], ["walk", 1100], ["land"], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["shoot", "Objects/GravityBox2"],
		["wait", 1.5], ["walk", 1150], ["land"], ["jump", "right", 0.5], ["land"], ["walk", 1359],
	],
	21: [
		["walk", 185], ["jump", "right", 0.35], ["pulse", "right", 0.6], ["land"], ["walk", 340], ["land"],
		["walk", 345], ["jump", "right", 0.5], ["pulse", "right", 1.1], ["land"], ["walk", 712], ["pulse"],
		["wait", 1.0], ["jump", "right", 1.0], ["land"], ["walk", 940], ["walk", 950], ["jump", "right", 0.45],
		["pulse", "right", 1.1], ["land"], ["walk", 1135], ["jump", "right", 0.35], ["pulse", "right", 0.8], ["land"],
		["walk", 1449],
	],
	22: [
		["walk", 90], ["flip"], ["land"], ["walk", 200], ["jump", "right", 0.5], ["pulse", "right", 1.0],
		["land"], ["walk", 639], ["flip"], ["land"], ["pulse"], ["wait", 1.2],
		["walk", 760], ["jump", "right", 0.8], ["land"], ["walk", 975], ["jump", "right", 0.2], ["land"],
		["jump", "up", 0.4], ["pulse", "right", 0.9], ["land"], ["walk", 1118], ["right", 0.08], ["pulse", "right", 1.0],
		["land"], ["walk", 1557],
	],
	23: [
		["walk", 160], ["jump", "up", 0.4], ["pulse"], ["wait", 1.2], ["walk", 576], ["shoot", "Objects/GravityBox2"],
		["wait", 1.5], ["walk", 615], ["pulse"], ["wait", 1.0], ["jump", "right", 0.5], ["pulse", "right", 1.1],
		["land"], ["walk", 960], ["shoot", "Objects/GravityBox3"], ["wait", 1.5], ["walk", 1090], ["jump", "right", 0.2],
		["land"], ["jump", "up", 0.4], ["pulse", "right", 0.9], ["land"], ["walk", 1233],
	],
	24: [
		["walk", 120], ["wait", 1.2], ["walk", 300], ["jump", "up", 0.35], ["pulse", "right", 0.8], ["land"],
		["walk", 420], ["pulse"], ["wait", 1.0], ["walk", 830], ["land"], ["walk", 855],
		["walk", 930], ["land"], ["shoot", "Objects/GravityBox2"], ["wait", 1.2], ["shoot", "Objects/GravityBox2"], ["wait", 1.5],
		["walk", 975], ["land"], ["jump", "right", 0.5], ["land"], ["walk", 1095], ["land"],
		["walk", 1251], ["jump", "up", 0.3], ["right", 0.4], ["land"], ["walk", 1380], ["right", 0.08],
		["pulse", "right", 1.0], ["land"], ["walk", 1809],
	],
}

const SECRETS: Dictionary = {
	3: [
		["walk", 115], ["flip"], ["land"], ["walk", 135], ["flip"], ["land"],
		["walk", 255], ["flip"], ["land"], ["walk", 545], ["flip_move", "right", 0.25], ["land"],
		["walk", 688], ["flip"], ["land"], ["walk", 940], ["flip"], ["land"],
		["walk", 1030], ["jump", "right", 0.4], ["land"], ["walk", 1305],
	],
	4: [
		["walk", 150], ["shoot", "Objects/GravityBox3"], ["wait", 1.2], ["walk", 470], ["jump", "right", 0.4], ["land"],
		["walk", 525], ["jump", "right", 0.5], ["land"], ["walk", 650], ["shoot", "Objects/GravityBox"], ["wait", 1.2],
		["walk", 900], ["shoot", "Objects/GravityBox2"], ["wait", 1.2], ["jump", "right", 0.5], ["walk", 1017], ["land"],
		["flip"], ["land"], ["walk", 1180], ["flip"], ["land"], ["walk", 1431],
	],
	5: [
		["walk", 140], ["shoot", "Interactables/Lever3"], ["wait", 0.6], ["walk", 340], ["jump", "right", 0.6], ["land"],
		["walk", 495], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 560], ["flip"], ["land"],
		["walk", 620], ["flip"], ["land"], ["walk", 783], ["shoot", "Interactables/Lever"], ["wait", 0.8],
		["walk", 860], ["flip"], ["land"], ["walk", 1050], ["shoot", "Interactables/Lever2"], ["wait", 0.6],
		["flip"], ["land"], ["walk", 1280], ["jump", "right", 0.6], ["land"], ["walk", 1420],
		["jump", "right", 0.5], ["land"], ["walk", 1593],
	],
	6: [
		["walk", 185], ["jump", "right", 0.4], ["land"], ["walk", 470], ["flip"], ["land"],
		["walk", 470], ["flip"], ["land"], ["walk", 225], ["land"], ["walk", 295],
		["flip"], ["land"], ["walk", 495], ["flip"], ["land"], ["walk", 650],
		["flip"], ["land"], ["walk", 925], ["land"], ["walk", 1010], ["flip"],
		["land"], ["walk", 1359],
	],
	7: [
		["walk", 189], ["walk", 240], ["land"], ["walk", 387], ["walk", 470], ["land"],
		["walk", 495], ["walk", 380], ["land"], ["walk", 333], ["walk", 440], ["land"],
		["walk", 495], ["jump", "right", 0.5], ["land"], ["walk", 655], ["wait_box", "Objects/GravityBox", 165], ["walk", 750],
		["flip"], ["land"], ["flip"], ["land"], ["walk", 780], ["wait_box", "Objects/GravityBox2", 165],
		["walk", 870], ["walk", 935], ["walk", 990], ["land"], ["walk", 1017],
	],
	8: [
		["walk", 140], ["jump", "up", 0.5], ["land"], ["walk", 230], ["flip"], ["land"],
		["walk", 470], ["flip"], ["land"], ["walk", 490], ["jump", "right", 0.5], ["land"],
		["walk", 525], ["jump", "right", 0.45], ["walk", 640], ["land"], ["walk", 655], ["jump", "right", 0.4],
		["walk", 783], ["land"], ["flip"], ["land"], ["flip"], ["land"],
		["walk", 790], ["jump", "right", 0.4], ["walk", 910], ["land"], ["walk", 915], ["jump", "right", 0.4],
		["walk", 1030], ["land"], ["walk", 1160], ["walk", 1260], ["shoot", "Objects/GravityBox"], ["wait", 1.2],
		["walk", 1345], ["flip"], ["land"], ["walk", 1720],
	],
	9: [
		["walk", 300], ["walk", 470], ["jump", "right", 0.4], ["land"], ["walk", 640], ["flip"],
		["land"], ["flip"], ["land"], ["walk", 690], ["land"], ["walk", 780],
		["walk", 800], ["walk", 940], ["shoot", "Objects/GravityBox2"], ["wait", 1.2], ["walk", 1300], ["jump", "right", 0.5],
		["walk", 1425], ["land"], ["walk", 1425], ["jump", "right", 0.5], ["land"], ["walk", 1557],
	],
	10: [
		["shoot", "Objects/GravityBox"], ["wait", 1.0], ["walk", 125], ["flip"], ["land"], ["walk", 600],
		["wait", 0.3], ["shoot", "Objects/GravityBox"], ["wait", 1.2], ["walk", 690], ["flip"], ["land"],
		["walk", 760], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["walk", 780], ["flip"], ["land"],
		["walk", 1250], ["flip"], ["land"], ["walk", 1465], ["flip"], ["land"],
		["walk", 1475], ["flip"], ["land"], ["walk", 1665],
	],
	11: [
		["walk", 230], ["flip"], ["land"], ["walk", 120], ["land"], ["walk", 340],
		["land"], ["walk", 400], ["walk", 110], ["land"], ["walk", 300], ["walk", 335],
		["walk", 300], ["land"], ["walk", 142], ["until_y", 370], ["walk", 200], ["land"],
		["walk", 320], ["flip"], ["land"], ["walk", 425], ["flip"], ["land"],
		["flip"], ["land"], ["walk", 270], ["flip"], ["land"], ["walk", 63],
	],
	12: [
		["walk", 100], ["shoot", "Interactables/Lever"], ["wait", 0.8], ["walk", 432], ["flip"], ["land"],
		["flip"], ["land"], ["walk", 470], ["walk", 500], ["flip"], ["land"],
		["walk", 760], ["flip"], ["land"], ["walk", 1000], ["walk", 1060], ["jump", "right", 0.5],
		["land"], ["walk", 1268], ["wait", 0.8], ["walk", 1400], ["flip"], ["land"],
		["walk", 1660], ["flip"], ["land"], ["walk", 1719],
	],
	13: [
		["walk", 100], ["shoot", "Interactables/Lever2"], ["wait", 0.6], ["walk", 330], ["shoot", "Interactables/Lever2"], ["wait", 0.6],
		["walk", 630], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["flip"], ["land"], ["walk", 855],
		["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 1100], ["flip"], ["land"], ["walk", 1160],
		["walk", 1285], ["wait_box", "Objects/GravityBox", 300], ["walk", 1395], ["wait_box", "Objects/GravityBox2", 300], ["walk", 1530], ["walk", 1560],
		["shoot", "Interactables/Lever3"], ["wait", 0.6], ["walk", 1770], ["flip"], ["land"], ["flip"],
		["land"], ["shoot", "Interactables/Lever3"], ["wait", 0.6], ["walk", 2061],
	],
	14: [
		["walk", 100], ["flip"], ["land"], ["walk", 900], ["flip"], ["land"],
		["walk", 300], ["land"], ["walk", 441], ["walk", 666], ["flip"], ["land"],
		["walk", 893], ["flip"], ["land"], ["walk", 1000], ["flip"], ["land"],
		["walk", 1197], ["walk", 1000], ["flip"], ["land"], ["walk", 893], ["flip"],
		["land"], ["walk", 666], ["flip"], ["land"], ["walk", 1359],
	],
	15: [
		["walk", 100], ["shoot", "Interactables/Lever2"], ["wait", 0.6], ["walk", 400], ["walk", 600], ["wait", 0.8],
		["walk", 745], ["walk", 690], ["land"], ["walk", 675], ["walk", 625], ["wait_box", "Objects/GravityBox", 570],
		["walk", 500], ["wait_box", "Objects/GravityBox2", 570], ["walk", 400], ["walk", 279], ["flip"], ["land"],
		["flip"], ["land"], ["walk", 99], ["flip"], ["land"], ["walk", 245],
		["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 495], ["shoot", "Interactables/Lever"], ["wait", 0.6], ["walk", 760],
		["flip"], ["land"], ["walk", 873], ["walk", 1071], ["flip"], ["land"],
		["walk", 990], ["flip"], ["land"], ["walk", 820], ["flip"], ["land"],
		["walk", 515], ["flip"], ["land"], ["walk", 153],
	],
	16: [
		["walk", 117], ["flip"], ["land"], ["flip"], ["land"], ["walk", 400],
		["land"], ["walk", 440], ["walk", 520], ["land"], ["walk", 640], ["wait", 0.5],
		["walk", 680], ["land"], ["walk", 880], ["walk", 1020], ["jump", "right", 0.6], ["land"],
		["walk", 1300], ["land"], ["walk", 1413],
	],
	17: [
		["walk", 160], ["land"], ["flip"], ["land"], ["walk", 700], ["flip"],
		["land"], ["walk", 790], ["shoot", "Objects/GravityBox"], ["wait", 1.2], ["walk", 870], ["land"],
		["flip"], ["land"], ["walk", 983], ["wait", 0.8], ["walk", 1060], ["wait", 0.4],
		["walk", 1190], ["flip"], ["land"], ["walk", 1240], ["jump", "right", 0.4], ["land"],
		["flip"], ["land"], ["walk", 1530], ["jump", "right", 0.6], ["land"], ["walk", 1855],
		["walk", 1962], ["land"], ["flip"], ["land"], ["walk", 1917],
	],
	18: [
		["walk", 120], ["wait", 1.2], ["walk", 290], ["wait_box", "Objects/GravityBox2", 552], ["walk", 580], ["wait", 1.2],
		["walk", 400], ["wait_box", "Objects/GravityBox", 336], ["walk", 200], ["wait", 1.2], ["walk", 260], ["flip"],
		["land"], ["walk", 63], ["flip"], ["land"], ["walk", 260], ["shoot", "Interactables/Lever"],
		["wait", 0.6], ["walk", 729],
	],
	19: [
		["walk", 80], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["walk", 480], ["shoot", "Objects/GravityBox3"], ["wait", 1.2],
		["walk", 790], ["flip"], ["land"], ["shoot", "Objects/GravityBox"], ["wait", 1.0], ["shoot", "Objects/GravityBox"],
		["wait", 1.5], ["flip"], ["land"], ["walk", 855], ["land"], ["walk", 702],
		["walk", 815], ["jump", "right", 0.35], ["land"], ["walk", 1062], ["jump", "up", 0.3], ["right", 0.4],
		["land"], ["walk", 1269],
	],
	20: [
		["walk", 117], ["flip"], ["land"], ["walk", 150], ["flip"], ["land"],
		["walk", 80], ["shoot", "Objects/GravityBox"], ["wait", 1.0], ["shoot", "Objects/GravityBox"], ["wait", 1.5], ["walk", 225],
		["land"], ["walk", 720], ["shoot", "Objects/GravityBox3"], ["wait", 1.5], ["walk", 830], ["wait", 1.4],
		["walk", 950], ["walk", 1100], ["land"], ["shoot", "Objects/GravityBox2"], ["wait", 1.0], ["shoot", "Objects/GravityBox2"],
		["wait", 1.5], ["walk", 1150], ["land"], ["jump", "right", 0.5], ["land"], ["walk", 1359],
	],
	21: [
		["walk", 185], ["jump", "right", 0.35], ["pulse", "right", 0.6], ["land"], ["walk", 340], ["land"],
		["walk", 345], ["jump", "right", 0.3], ["pulse", "right", 0.4], ["pulse", "right", 1.2], ["land"], ["walk", 712],
		["pulse"], ["wait", 1.0], ["jump", "right", 1.0], ["land"], ["walk", 940], ["walk", 950],
		["jump", "right", 0.45], ["pulse", "right", 1.1], ["land"], ["walk", 1135], ["jump", "right", 0.35], ["pulse", "right", 0.8],
		["land"], ["walk", 1449],
	],
	22: [
		["walk", 90], ["flip"], ["land"], ["walk", 200], ["jump", "right", 0.5], ["pulse", "right", 1.0],
		["land"], ["walk", 639], ["flip"], ["land"], ["pulse"], ["wait", 1.2],
		["walk", 760], ["jump", "right", 0.8], ["land"], ["walk", 975], ["jump", "right", 0.2], ["land"],
		["jump", "up", 0.4], ["pulse", "right", 0.9], ["land"], ["walk", 1118], ["right", 0.08], ["pulse", "right", 1.0],
		["land"], ["walk", 1458], ["flip"], ["land"], ["walk", 1470], ["flip"],
		["land"], ["walk", 1557],
	],
	23: [
		["walk", 160], ["jump", "up", 0.4], ["pulse"], ["wait", 1.2], ["walk", 300], ["flip"],
		["land"], ["walk", 330], ["jump", "right", 0.45], ["land"], ["walk", 412], ["land"],
		["flip"], ["land"], ["walk", 576], ["shoot", "Objects/GravityBox2"], ["wait", 1.5], ["walk", 615],
		["pulse"], ["wait", 1.0], ["jump", "right", 0.5], ["pulse", "right", 1.1], ["land"], ["walk", 960],
		["shoot", "Objects/GravityBox3"], ["wait", 1.5], ["walk", 1090], ["jump", "right", 0.2], ["land"], ["jump", "up", 0.4],
		["pulse", "right", 0.9], ["land"], ["walk", 1233],
	],
	24: [
		["walk", 120], ["wait", 1.2], ["walk", 300], ["jump", "up", 0.35], ["pulse", "right", 0.8], ["land"],
		["walk", 420], ["pulse"], ["wait", 1.0], ["walk", 765], ["flip"], ["land"],
		["flip"], ["land"], ["walk", 830], ["land"], ["walk", 855], ["walk", 930],
		["land"], ["shoot", "Objects/GravityBox2"], ["wait", 1.2], ["shoot", "Objects/GravityBox2"], ["wait", 1.5], ["walk", 975],
		["land"], ["jump", "right", 0.5], ["land"], ["walk", 1095], ["land"], ["walk", 1251],
		["jump", "up", 0.3], ["right", 0.4], ["land"], ["walk", 1380], ["right", 0.08], ["pulse", "right", 1.0],
		["land"], ["walk", 1809],
	],
}
