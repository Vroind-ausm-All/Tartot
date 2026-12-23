class_name Spielerfigur
extends Node2D
## Der Narr als Spielerfigur: er steht vor der Buehne und reagiert auf alles,
## was am Tisch geschieht. Die Posen sind gemalte Bilder (kunst/narr/), die
## Bewegung dazwischen ist Zeichentrick: stauchen, wechseln, federn.
##
## Ursprung sind die Fuesse. Die Figur weiss nichts von Regeln - der
## Kampftisch sagt ihr nur, was gerade passiert.

const ORDNER := "res://kunst/narr/"
const POSEN := ["idle", "karte", "treffer", "sieg", "niederlage", "schreck"]
## Anteil der Bildhoehe, auf dem die Fuesse stehen.
const FUSS := {"idle": 0.925, "karte": 0.89, "treffer": 0.88, "sieg": 0.89, "niederlage": 0.89, "schreck": 0.93}

@export var hoehe := 350.0

var pose := ""
var _bild: Sprite2D
var _zeit := 0.0
var _rest := 0.0
var _bleibt := false
# Federn: Stauchung, Versatz
var _s := 0.0
var _s_v := 0.0
var _x := 0.0
var _x_v := 0.0


func _ready() -> void:
	_bild = Sprite2D.new()
	_bild.centered = false
	add_child(_bild)
	_setzen("idle")


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, hoehe * 0.24, Color(0, 0, 0, 0.45))


func _setzen(neu: String) -> void:
	pose = neu
	var t: Texture2D = load(ORDNER + neu + ".png")
	_bild.texture = t
	var m := hoehe / t.get_height()
	_bild.scale = Vector2(m, m)
	_bild.offset = Vector2(-t.get_width() * 0.5, -t.get_height() * float(FUSS[neu]))


## Eine Pose zeigen; nach `dauer` Sekunden steht er wieder (0: sie bleibt).
func zeigen(neu: String, dauer := 0.9) -> void:
	if _bleibt or neu not in POSEN:
		return
	_bleibt = dauer <= 0.0
	_rest = dauer
	if neu != pose:
		_setzen(neu)
	_s_v += 5.5 if neu != "treffer" else -7.0
	if neu == "treffer":
		_x_v -= 420.0


func _process(delta: float) -> void:
	delta = minf(delta, 1.0 / 30.0)
	_zeit += delta
	if _rest > 0.0:
		_rest -= delta
		if _rest <= 0.0 and pose != "idle":
			_setzen("idle")
			_s_v -= 3.0
	_s_v += -_s * 260.0 * delta
	_s_v *= exp(-11.0 * delta)
	_s += _s_v * delta
	_x_v += -_x * 160.0 * delta
	_x_v *= exp(-10.0 * delta)
	_x += _x_v * delta
	var atem := sin(_zeit * 3.2) * 0.012 if pose == "idle" else 0.0
	var sprung := absf(sin(_zeit * 7.0)) * 26.0 if pose == "sieg" else 0.0
	var m := hoehe / _bild.texture.get_height()
	_bild.scale = Vector2(1.0 - _s * 0.6 - atem * 0.6, 1.0 + _s + atem) * m
	_bild.position = Vector2(_x, -sprung)
	_bild.rotation = sin(_zeit * 1.6) * 0.018 if pose == "idle" else _x * 0.0015
