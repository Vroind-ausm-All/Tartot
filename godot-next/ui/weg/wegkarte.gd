class_name Wegkarte
extends Control
## Die Weltkarte: der Weg des Narren vom Jahrmarkt hinauf zur Schwarzen
## Spirale. Sie zeigt nur, was der Kern schon weiss - Kampfindex, Bosse,
## Finale - und unten die Wege, die er gerade anbietet.

signal gewaehlt(weg: int)

const START := Vector2(540, 1330)
## Seitliches Pendeln und Hoehe des Wegs (Anteil je Knoten).
const OBEN := 330.0
const NARR := "res://kunst/narr/idle.png"

var game: GameController
var _zeit := 0.0
var _figur: Spielerfigur


func _init(p_game: GameController) -> void:
	game = p_game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func anzahl() -> int:
	return ActCatalog.ACT_COUNT * ActCatalog.FIGHTS_PER_ACT + 1


static func ort(i: int) -> Vector2:
	var t := float(i) / (anzahl() - 1)
	return Vector2(540.0 + sin(i * 1.15) * 250.0 * (1.0 - t * 0.55), lerpf(START.y, OBEN, t))


func _ready() -> void:
	var bild := TextureRect.new()
	bild.texture = load("res://kunst/karte.jpg")
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bild.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bild.modulate = Color(1.25, 1.2, 1.15)
	bild.show_behind_parent = true
	add_child(bild)
	_schrift()
	_figur = Spielerfigur.new()
	_figur.hoehe = 210.0
	add_child(_figur)
	var da := mini(game.run.fight_index, anzahl() - 1)
	_figur.position = ort(da) + Vector2(0, -8)
	# Er wandert ein Stueck zum naechsten Halt und wartet dort auf die Wahl.
	if da + 1 < anzahl():
		var t := create_tween()
		t.tween_property(_figur, "position", ort(da).lerp(ort(da + 1), 0.45) + Vector2(0, -8), 0.9).set_trans(Tween.TRANS_SINE).set_delay(0.35)
	_wege()


func _process(delta: float) -> void:
	_zeit += delta
	queue_redraw()


func _draw() -> void:
	var n := anzahl()
	var da := game.run.fight_index
	for i in n - 1:
		var a := ort(i)
		var b := ort(i + 1)
		var schritte := 7
		for k in range(1, schritte):
			var p := a.lerp(b, float(k) / schritte)
			draw_circle(p, 7.0, Color("1A1412"))
			draw_circle(p, 4.5, TarotStil.GOLD_HELL if i < da else Color("8F7A5A"))
	for i in n:
		var p := ort(i)
		var boss := i == n - 1 or i % ActCatalog.FIGHTS_PER_ACT == ActCatalog.FIGHTS_PER_ACT - 1
		var r := 44.0 if boss else 24.0
		var naechster := i == da + 1
		if naechster:
			draw_circle(p, r + 14.0 + sin(_zeit * 4.0) * 6.0, Color(0.95, 0.78, 0.35, 0.35))
		draw_circle(p, r + 5.0, Color("1A1412"))
		draw_circle(p, r, TarotStil.GOLD if i <= da or naechster else Color("6B5B45"))
		draw_circle(p, r - 5.0, Color("7A1A1E") if boss else (Color("3B4A8C") if i > da else Color("2A221E")))
		if boss:
			_stern(p, r * 0.52, TarotStil.PAPIER if i > da else TarotStil.GOLD)
		elif i <= da:
			draw_polyline(PackedVector2Array([p + Vector2(-9, 0), p + Vector2(-2, 8), p + Vector2(10, -8)]), TarotStil.GOLD_HELL, 5.0, true)


func _stern(p: Vector2, r: float, farbe: Color) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := -PI / 2.0 + TAU * i / 16.0
		pts.append(p + Vector2(cos(a), sin(a)) * (r if i % 4 == 0 else (r * 0.62 if i % 2 == 0 else r * 0.38)))
	draw_colored_polygon(pts, farbe)


func _platte(text: String, mitte: Vector2, breite: float, groesse: int, farbe: Color) -> void:
	var hoch := groesse * 1.75
	add_child(TarotStil.tafel_knoten(mitte - Vector2(breite, hoch) * 0.5, Vector2(breite, hoch)))
	var l := TarotStil.label(text, groesse, farbe, false, 4)
	l.position = mitte - Vector2(breite, hoch) * 0.5
	l.size = Vector2(breite, hoch)
	add_child(l)


func _schrift() -> void:
	var run := game.run
	_platte("WOHIN FÜHRT DEIN WEG?", Vector2(540, 80), 800, 50, TarotStil.PAPIER)
	_platte("%d/%d LP   ·   %d Gold   ·   %d Karten   ·   Resonanz %d/10" % [run.hp, run.max_hp, run.gold, run.deck.size(), run.deck_resonance],
		Vector2(540, 166), 900, 32, TarotStil.GOLD_HELL)
	for a in ActCatalog.ACT_COUNT:
		var i := a * ActCatalog.FIGHTS_PER_ACT + ActCatalog.FIGHTS_PER_ACT - 1
		var p := ort(i)
		var def := ActCatalog.find(run.act_bosses[a]) if a < run.act_bosses.size() else null
		var name := def.name if def != null else "AKT %d" % (a + 1)
		var links := p.x > 540.0
		_platte(name.to_upper(), Vector2(clampf(p.x + (-250.0 if links else 250.0), 250.0, 830.0), p.y - 8.0), 380, 27, TarotStil.PAPIER if i > run.fight_index else TarotStil.SEPIA)


func _wege() -> void:
	var run := game.run
	var naechster := run.fight_index + 1
	var info := ""
	if not ActCatalog.is_spiral(naechster):
		var boss: EnemyDefinition = game.finale_of_run() if ActCatalog.is_finale(naechster) or run.act() == 4 else game.upcoming_boss()
		if boss != null:
			var bis := ActCatalog.fights_until_boss(naechster)
			info = "Als Nächstes: %s." % boss.name if bis == 0 else "Noch %d %s bis %s." % [bis, "Kampf" if bis == 1 else "Kämpfe", boss.name]
			for r in boss.rules:
				info += " " + ActCatalog.rule_text(r, 0, boss.rules_weakened)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 10)
	spalte.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	spalte.grow_vertical = Control.GROW_DIRECTION_BEGIN
	spalte.offset_left = 70
	spalte.offset_right = -70
	spalte.offset_bottom = -46
	spalte.offset_top = -46
	add_child(spalte)
	if info != "":
		var kasten := PanelContainer.new()
		kasten.add_theme_stylebox_override("panel", TarotStil.tafel())
		var l := TarotStil.label(info, 28, TarotStil.PAPIER, true, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kasten.add_child(l)
		spalte.add_child(kasten)
	for weg in game.paths:
		var w: int = weg
		var b := Thema.button(load("res://ui/main.gd").path_label(w))
		b.custom_minimum_size.y = 108
		b.pressed.connect(func(): gewaehlt.emit(w))
		spalte.add_child(b)
