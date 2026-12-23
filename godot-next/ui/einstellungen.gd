class_name Einstellungen
extends RefCounted
## Vorlieben des Spielers an einer Stelle: Tempo, ruhige Bewegung, Ton.
## Tempo beschleunigt nur die Darstellung - der Kern kennt keine Zeit.

const DATEI := "user://einstellungen.json"
const TEMPI := [1.0, 1.5, 2.0]

static var tempo := 1.0
## Reduzierte Bewegung: kein Wackeln, keine Parallaxe, kein Zoom.
static var ruhig := false
static var ton := true
static var hilfe_gesehen := false


static func laden() -> void:
	if FileAccess.file_exists(DATEI):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
		if d is Dictionary:
			tempo = clampf(float(d.get("tempo", 1.0)), 1.0, 2.0)
			ruhig = bool(d.get("ruhig", false))
			ton = bool(d.get("ton", true))
			hilfe_gesehen = bool(d.get("hilfe", false))
	anwenden()


static func sichern() -> void:
	anwenden()
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"tempo": tempo, "ruhig": ruhig, "ton": ton, "hilfe": hilfe_gesehen}))


static func anwenden() -> void:
	AudioServer.set_bus_mute(0, not ton)


static func tempo_weiter() -> void:
	tempo = TEMPI[(TEMPI.find(tempo) + 1) % TEMPI.size()]
	sichern()


## Die drei Schalter als Knoepfe in einen Behaelter.
static func knoepfe(box: Container, nach: Callable) -> void:
	for e in [["TEMPO  ×%s" % str(tempo).replace(".0", "").replace(".", ","), func(): tempo_weiter()],
			["BEWEGUNG  %s" % ("RUHIG" if ruhig else "VOLL"), func(): ruhig = not ruhig; sichern()],
			["TON  %s" % ("AN" if ton else "AUS"), func(): ton = not ton; sichern()]]:
		var b := Thema.button(e[0])
		b.custom_minimum_size.y = 92
		var tun: Callable = e[1]
		b.pressed.connect(func(): tun.call(); nach.call())
		box.add_child(b)
