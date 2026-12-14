# Konzept · TAROCKS OMEN (Higgsfield, 2026-12-14)

Visuelles Konzept des aktuellen Stands. Der Narr ist die Spielerfigur, mit dem
eigenständigen Gesicht aus `assets/charaktere/narr_v2/variante_2.png`. Ihr
Higgsfield-Job diente bei allen Bildern als Bildreferenz, deshalb ist das
Gesicht überall gleich. Modell GPT Image 2.6, Qualität hoch. Kosten etwa
7,5 Credits; seit der Freigabe insgesamt etwa 17,5 von 40.

| Datei | Inhalt | Entspricht im Spiel |
|---|---|---|
| `01_arkanablatt_narr.png` | Arkana-Blatt des Narren im Stil der Boss-Blätter: Hauptszene, Palette, Sprite-Reihen (12 FPS), Storyboard mit 8 Bildern | Briefing und Animationsliste der Spielerfigur |
| `02_kampfschirm.png` | Kampfschirm hochkant: Turm auf der Bühne, der Narr links vor dem Tisch, drei Zeitplätze, Hand aus randlosen Karten mit Holo, Fußleiste | `ui/tisch/kampftisch.gd` plus neue Spielerfigur |
| `03_turm_greift.png` | Schlüsselmoment: Der Turm greift aus der Bühne und zerschlägt den Platz ZUKUNFT, der Narr erschrickt | `GreifArm` und `_turm_greift` |
| `04_weltkarte.png` | Vertikale Weltkarte: Jahrmarkt, Wald, Spiegelsaal, See, schwarze Spirale; Knoten für Kampf, Händler, Ritual, Orakel, Ereignis, Rast, Boss | neue Szene über der bestehenden Wegwahl |
| `05_karten.png` | Kartendesign: Narr, Turm, Mond, Tod, Welt, randlos mit Goldrahmen, Nummer, Band und Stein; Holo-Folie | `karten_front.gd` und Kartenshader |
| `06_titel.png` | Titelbild: Kinobühne mit Vorhang und Projektor, der Narr mischt Karten, Knöpfe RUN BEGINNEN, TAGESKARTE, EINSTELLUNGEN | `ui/main.gd` Titel |

**Status: Konzept, nicht freigegeben.** Eingebrannte Texte sind nur
Illustration. Im Spiel rendert Godot alle Texte. Einige Bilder tragen
englische Beschriftungen, etwa „THE FOOL“ und die Knotenlegende der Weltkarte.
