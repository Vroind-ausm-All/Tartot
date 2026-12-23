extends Node
## Spielt wie ein Mensch ueber echte Eingaben: Titel, Figur, Spielhilfe,
## Karte antippen, Platz antippen, langes Druecken, Ausfuehren.
##   xvfb-run godot --path godot-next --rendering-driver opengl3 res://tests/spieltest.tscn -- --shots=ordner
var _o := ""
var _f := 0

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): _o = a.substr(8)
	if _o != "": DirAccess.make_dir_recursive_absolute(_o)
	var spiel: Node = get_tree().root.get_node("Spiel")
	spiel.use_test_storage()
	spiel.im_test = false
	Einstellungen.hilfe_gesehen = false
	var main: Control = load("res://ui/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await _w(0.6)
	await _knopf(main, "RUN BEGINNEN")
	await _foto("a_figur")
	await _knopf(main, "RUN BEGINNEN")
	_pruefe(main.current is Kampftisch, "Kampf beginnt")
	await _w(2.5)
	await _foto("b_hilfe")
	await _knopf(main, "ALLES KLAR")
	var t := main.current as Kampftisch
	await _bis(func(): return not t.gesperrt and t._tisch.hand.size() == 5)
	await _w(1.2)
	await _foto("c_hand")
	# langes Druecken
	await _druck(t._tisch.hand[2].global_position, 0.8)
	await _foto("d_erklaerung")
	_pruefe(t._detail.offen, "langes Druecken oeffnet die Erklaerung")
	await _los()
	_pruefe(not t._detail.offen, "Loslassen schliesst sie")
	# Antippen: Karte, dann Platz
	for i in 3:
		await _tipp(t._tisch.hand[0].global_position)
		await _tipp(t._tisch.plaetze[i].global_position)
	_pruefe(t._tisch.legung().size() == 3, "drei Karten durch Antippen gelegt")
	# Ziehen: vom ersten Platz zurueck auf die Hand und wieder hin
	await _maus(t._tisch.plaetze[0].global_position, true)
	await _bewegen(t._tisch.plaetze[0].global_position, Vector2(540, 1500))
	_p = Vector2(540, 1500)
	await _los()
	_pruefe(t._tisch.legung().size() == 2, "Karte zurueck auf die Hand gezogen")
	var k: TarotKarte = t._tisch.hand[0]
	await _maus(k.global_position, true)
	await _bewegen(k.global_position, t._tisch.plaetze[0].global_position)
	_p = t._tisch.plaetze[0].global_position
	await _los()
	_pruefe(t._tisch.legung().size() == 3, "Karte auf den Platz gezogen")
	await _w(0.6)
	await _foto("e_legung")
	await _knopf(main, "SCHICKSAL")
	_pruefe(t.gesperrt, "Knopf fuehrt den Zug aus")
	await _w(2.0)
	await _foto("f_zug")
	await _bis(func(): return not is_instance_valid(t) or not t.gesperrt or t._fertig)
	_pruefe(spiel.hat_spielstand(), "Run gespeichert")
	if is_instance_valid(t) and not t._fertig:
		t.zum_titel.emit()
		await _w(0.5)
		await _knopf(main, "WEITERSPIELEN")
		_pruefe(main.current is Kampftisch, "Weiterspielen setzt den Kampf fort")
	print("SPIELTEST fehler=%d" % _f)
	spiel._clear_run_file()
	get_tree().quit(1 if _f else 0)

func _pruefe(ok: bool, was: String) -> void:
	print(("ok    " if ok else "FEHLT ") + was)
	if not ok: _f += 1

func _w(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _bis(b: Callable) -> void:
	var ende := Time.get_ticks_msec() + 40000
	while not b.call() and Time.get_ticks_msec() < ende:
		await get_tree().process_frame

func _maus(p: Vector2, an: bool) -> void:
	var m := InputEventMouseMotion.new()
	m.position = get_viewport().get_screen_transform() * p
	m.global_position = m.position
	Input.parse_input_event(m)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = an
	e.position = m.position
	e.global_position = m.position
	Input.parse_input_event(e)
	await get_tree().process_frame
	await get_tree().process_frame

var _p := Vector2.ZERO

func _druck(p: Vector2, s: float) -> void:
	_p = p
	await _maus(p, true)
	await _w(s)

func _bewegen(von: Vector2, nach: Vector2) -> void:
	for i in 10:
		var m := InputEventMouseMotion.new()
		m.position = get_viewport().get_screen_transform() * von.lerp(nach, (i + 1) / 10.0)
		m.global_position = m.position
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(m)
		await get_tree().process_frame

func _los() -> void:
	await _maus(_p, false)
	await _w(0.25)

func _tipp(p: Vector2) -> void:
	await _druck(p, 0.05)
	await _los()

func _knopf(wurzel: Node, text: String) -> void:
	for b in get_tree().root.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with(text) and (b as Button).is_visible_in_tree():
			await _tipp((b as Button).get_global_rect().get_center())
			await _w(0.4)
			return
	_pruefe(false, "Knopf " + text)

func _foto(n: String) -> void:
	if _o == "": return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_o, n])
