class_name Spielhilfe
extends Control
## Kurze Anleitung, einmal vor dem ersten Kampf und jederzeit im Beutel.

signal geschlossen

const TEXT := """[b]Leg bis zu drei Karten[/b] auf Vergangenheit, Gegenwart und Zukunft. Zieh sie dorthin oder tippe erst die Karte, dann den Platz an.

[color=#F0CD80]Vergangenheit[/color] wirkt mit 90 %, [color=#F0CD80]Gegenwart[/color] mit 100 %.
[color=#F0CD80]Zukunft[/color] wirkt mit 150 % – aber erst, nachdem der Gegner dran war.

[b]Blau mal Rot[/b] ist dein Schicksalsschaden. Ergeben drei Karten zusammen [color=#F0CD80]21[/color], rufst du DIE WELT.

Oben links steht, [b]was der Gegner vorhat[/b]. Solange seine Haltung steht, bremst sie große Treffer.

[b]Halte eine Karte gedrückt[/b], um sie groß zu sehen und ihre Erklärung zu lesen."""


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	var grund := ColorRect.new()
	grund.color = Color(0.03, 0.02, 0.02, 0.78)
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(grund)
	var mitte := CenterContainer.new()
	mitte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(mitte)
	var kasten := PanelContainer.new()
	kasten.add_theme_stylebox_override("panel", TarotStil.platte("tafel.png", Vector4(30, 30, 30, 30), Vector4(50, 40, 50, 44)))
	mitte.add_child(kasten)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 26)
	kasten.add_child(spalte)
	spalte.add_child(TarotStil.label("SO SPIELST DU", 60, TarotStil.GOLD_HELL, false, 4))
	var t := RichTextLabel.new()
	t.bbcode_enabled = true
	t.fit_content = true
	t.scroll_active = false
	t.custom_minimum_size = Vector2(840, 0)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_font_override("normal_font", TarotStil.text())
	t.add_theme_font_override("bold_font", TarotStil.titel())
	t.add_theme_font_size_override("normal_font_size", 37)
	t.add_theme_font_size_override("bold_font_size", 40)
	t.add_theme_color_override("default_color", TarotStil.PAPIER)
	t.text = TEXT
	spalte.add_child(t)
	var b := Thema.button("ALLES KLAR", true)
	b.pressed.connect(func(): geschlossen.emit(); queue_free())
	spalte.add_child(b)
