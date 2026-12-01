# M0 · Projekt-Audit (Masterprompt „Tarocks Omen“)

Stand: 2026-12-01 · Branch `claude/compassionate-archimedes-ebvgo2` (neu ab `main` f223506)

Dieses Audit vergleicht den Masterprompt mit dem, was im Repository steht.
„Bestätigt“ heißt: im Code gelesen oder durch einen Test belegt, der im
Oktober 2026 lief (`docs/GODOT_HANDOFF.md` Abschnitt 5). **In dieser Sitzung
wurde kein Test ausgeführt.** Der Container hat derzeit weder Godot noch
Blender; beides muss vor M2 wieder eingerichtet werden.

---

## 1. Technik-Bestand

| Teil | Stand | Status |
|---|---|---|
| `godot-next/` | Godot **4.7.2**, GDScript, GL Compatibility, Hochformat 1080 × 1920 | Hauptprojekt |
| `godot-next/core/` | Regelkern als GDScript-Port des C#-Kerns | Parität 99/99 Fälle (Okt. 2026, nach der Narr-Änderung laut Commit 032b24e erneut 99/99) |
| `unity/Assets/Tartot/Core/` + `src/Tartot.Tests` | C#-Regelkern, 281+ Tests (plus `FoolTests`) | Regel- und Testreferenz |
| `godot-karten/` | Godot 4.4 .NET-Demo des Kartentischs | Vorläufer, inhaltlich in godot-next übernommen |
| `godot/`, `reference/godot/` | alter Prototyp mit anderen Regeln | HISTORISCH |
| Android | Debug-APK 0.3.0 gebaut und signiert | **auf keinem Gerät getestet** |

Ein Upgrade von Godot ist nicht nötig: 4.7.2 ist die aktuelle stabile Linie,
die das Projekt bereits nutzt.

## 2. Was bereits gut funktioniert (bestätigt)

- **Kernspielschleife** vollständig im Kern: Kampf → Belohnung → Wegwahl →
  Händler, Ritual, Orakel, Ereignis, Rast → Boss → Omen-Beute → nächster Akt →
  Finale → Spirale, Niederlage → Run-Bericht → neuer Run. Der UI-Durchlauf
  baut alle 11 Phasen ohne Skriptfehler.
- **Die drei Zeitebenen sind eindeutig definiert** (Code, nicht Vorschlag):
  Bis zu drei Karten je Zug werden auf **Vergangenheit (90 %)**, **Gegenwart
  (100 %)** und **Zukunft (150 %, wirkt nach der Gegneraktion)** gelegt
  (`CombatSystem.ApplyCard`, `ResolveTurn`). Es sind Legeplätze, die Stärke
  und Zeitpunkt einer Karte bestimmen – keine Zustände. Bosse greifen
  sie an: Der Turm lässt Plätze einstürzen, Das Rad dreht sie, der Gehängte
  verkehrt sie, der Tod rettet eine gezeichnete Karte nur über die Zukunft.
- **Werte-Systeme**: Leben, Schild, Haltung, Fate-Schaden (Chips × Mult),
  Gold, Glück, Verdunkelung, Siegel und Phasen – im Kern, getestet.
- **Kartentisch** (`ui/tisch/kampftisch.gd`): Hand mit Feder-Bewegung, Ziehen
  auf Plätze, Vorschau, Wertungskaskade, Absicht, Regel-Tafel. Der Tisch
  rechnet nichts selbst; nach jeder Folge gleicht er sich mit dem Kern ab.
- **Modulare Karte** (`addons/tartot_karten/karte.gd`, `karten_front.gd`):
  Grundform/Rückseite, Rahmen und Ornamente, Motivfläche, Sinnbilder, Titel
  und Nummer, Werte und Zustände (umgekehrt, Stufe, Schimmer, verhüllt,
  gezeichnet) sowie Folie/Editionen als Shader. Alle Texte und Zahlen
  rendert Godot. Die Daten kommen aus dem Kernkatalog. Das erfüllt
  Abschnitt 7 des Masterprompts bereits weitgehend.
- **Langes Drücken** erklärt Karten, auch auf allen Seiten.
- **Bühne**: gemalte Figur mit Gummischlauch-Shader, Ebenen-Parallaxe,
  Effekte, Musik, Haptik. Turm, Mond und Tod greifen mit einem Arm auf den
  Tisch; je ein Laufzeittest belegt den Griff.
- **Trefferzeitpunkt aus der Animation**: Spielerschaden wird bei
  `BuehnenEffekte.einschlag` gezeigt, nicht per Timer. Der Zahlenwert kommt
  vorher aus dem Kern (`TurnResult`).
- **Der Narr** (main, Commit 032b24e): Motiv `major_0`, Charakterblatt und
  die Mechanik „Reise des Narren“ (zählt als 1–4, wenn das die 21 schließt),
  in C# und GDScript gleich, mit Tests.

## 3. Was optisch noch nicht dem Ziel entspricht

1. **Kartenkunst**: 28 von 78 Karten haben ein eigenes Motiv. Die anderen 50
   zeigen Sinnbilder. Die alten Motive sind nur 344 × 416 groß und wirken in
   der großen Ansicht weich. Der Narr hat eine größere Quelle (480 × 600).
2. **Gegner außerhalb der 13 Boss-Blätter**: 31 Gegner zeigen gerenderte
   **Pixel**-Blockouts (`addons/tartot_karten/gegner/`, 333 Dateien) vor einer
   fremden Bühne. Das bricht den Stil am sichtbarsten.
3. **Animation ohne Rig**: Eine Figur ist ein einzelnes Bild, das ein Shader
   biegt, staucht und wellt. Das wirkt lebendig, erlaubt aber keine
   gezeichneten Posen und keine eigenständig bewegten Arme, Augen oder Münder.
   Die Zustände des Masterprompts gibt es nur zum Teil:
   - vorhanden: Auftritt, Ruhe, Angriff, Treffer, Phase 2, Tod;
   - fehlt oder ist nicht benannt: ANTICIPATION und ATTACK_2 als eigene
     Zustände, SUMMON, SPECIAL, VICTORY.
4. **Greifarm** ist gezeichnet (Bezier und Handschuh) und nicht gemalt. Er
   passt zum Gummischlauch-Stil, aber nicht ganz zur Malerei.
5. **Weltkarte**: Die Wegwahl ist eine Liste aus Knöpfen. Eine sichtbare,
   vertikal fortschreitende Reise fehlt.
6. **Ähnlichkeitsrisiko**: Das Gesicht des Narren auf dem Charakterblatt
   (schwarzes Gesicht, Kuchenaugen, Kopf- und Ohrenform) und einige
   Boss-Figuren (etwa der Magier mit Zylinder) liegen sehr nahe an einer
   bekannten Disney-Figur der 1930er. Der Masterprompt verbietet erkennbare
   fremde Figuren. **Das sollte vor jeder weiteren Produktion korrigiert
   werden**, siehe offene Entscheidung E3.
7. **Keine Einstellungen für Bewegung und Tempo**: Animationen lassen sich
   nicht beschleunigen oder überspringen, und „reduzierte Bewegung“ fehlt.
   Übergangszeiten sind über viele Dateien verstreut.
8. **Performance unbekannt**: Jede Karte hat einen eigenen SubViewport. Auf
   echten Geräten ist nicht gemessen.

## 4. Wiederverwendbare Assets

| Asset | Pfad | Herkunft | Verwendung |
|---|---|---|---|
| 13 Boss-Blätter (+ Turm-Beute) | `assets/bossblaetter/*.jpg` | Referenzen des Auftraggebers | Art-Direction-Referenz; daraus zerlegt: |
| Bühnen, Figuren, Plätze | `godot-next/buehnen/<boss>/` | `tools/buehne/zerlegen.py` (Segment Anything) | im Spiel |
| 28 Kartenmotive | `addons/tartot_karten/kunst/motive/` | 27 aus Boss-Blättern, `major_0` aus Higgsfield | im Spiel; als Quelle zu klein |
| Narr-Charakterblatt | `assets/charaktere/` | Higgsfield, GPT Image 2.6 | Briefing-Grundlage, Gesicht überarbeiten |
| Rahmen, Rückseite, UI-Teile | `addons/tartot_karten/kunst/` | `tools/karten/vorlage.py`, `ui.py` | im Spiel |
| Schriften IM Fell, Oranienbaum | `addons/tartot_karten/schrift/` | OFL | verbindlich |
| Klänge und Musik | `addons/tartot_karten/klang/` | `tools/klang/*.py`, prozedural | im Spiel; später ersetzbar |
| Blender-Blockouts (31 Gegner, 50 Charms) | `assets/blockout/*.blend` | `tools/blender/` | **Pixel-Stil, nicht ziel-konform**; Proportionen und Silhouetten wiederverwendbar |
| Entwürfe | `docs/entwuerfe/` | eigene Mockups (270 × 480) | HISTORISCH |

## 5. Architektur: was sich ändern sollte

1. **Kein zweiter Kartendatenbestand.** Regeln und Kartenwerte bleiben im
   Kern (`GameCatalog`, paritätsgeprüft). `data/arcana/<id>.json` enthält nur
   die Darstellung, etwa Motiv, Figur, Animationsliste, Briefing und Farben.
   Ein Validierungsskript prüft, dass jede ID im Kern existiert und jede
   referenzierte Datei vorhanden ist.
2. **Figuren-Zustandsmaschine** über der Bühne: ein `FigurZustand` mit den
   Zuständen aus Abschnitt 8 des Masterprompts. Jede Animation liefert
   benannte Ereignisse (`treffer`, `ton`, `partikel`, `ende`). Die
   Schicht kann ein Shader-Bild, Cutout-Rig-Sprites oder Bildsequenzen
   abspielen, und alle drei sprechen dieselbe Schnittstelle.
3. **Zentrales Tempo** (`Tempo`-Autoload): alle Übergangszeiten an einer
   Stelle, mit Beschleunigen (×1, ×2, Überspringen) und reduzierter Bewegung
   (keine Parallaxe, kein Wackeln, kurze Fades), gespeichert in den
   Einstellungen.
4. **Einstellungsseite** mit Ton, Tempo, Bewegung und Haptik.
5. **Weltkarte als eigene Szene** auf den bestehenden Kerndaten (`paths`,
   Akt und Kampfindex). Der Kern bleibt unverändert.
6. **Ordnerstruktur**: die bestehende behalten. Neu kommen hinzu:
   - `godot-next/data/arcana/`,
   - `assets/source/<figur>/` (Blender- und Higgsfield-Quellen),
   - `assets/export/<figur>/` (Atlanten).

   Pfade werden nicht verschoben.
7. **Performance**: Karten in Ruhe auf ein gecachtes Bild umstellen (der
   SubViewport läuft nur bei Änderung, das passiert schon teilweise). Danach
   auf dem Gerät messen.

## 6. Widersprüche zwischen Masterprompt und Projekt

| Masterprompt | Projekt (Code) | Vorschlag |
|---|---|---|
| Name „TAROCKS OMEN“ | überall „TARTOT“ (Paket `com.tartot.prototype`, Titel, Doku) | **Entscheidung E1** |
| „Kartenkosten“ | es gibt **keine Kosten und kein Mana**; bis zu 3 Karten je Zug (bewusste Designentscheidung) | nicht einführen; „Kosten“ im Masterprompt als „Werte“ lesen |
| Der Narr als spielbare Kampfbühne mit Gegnerreaktion | Der Narr ist eine **Karte** (legendär), kein Gegner und keine Spielerfigur | **Entscheidung E2** |
| Weltkarte, vertikal, mit Abzweigungen | Wegwahl 2–3 Optionen je Schritt, als Liste | Vorschlag: vertikale Karte als Darstellung derselben Kerndaten |
| Akte und Bosse | 3 Akte × 5 Kämpfe, 8 Bosse, Finale (Welt **oder** Rote Sonne), Spirale | gilt so (Code) |
| Schutz | Schild (Spieler), Haltung (Gegner) | gilt so |
| 12 FPS für Posen | bisher kontinuierliche Shader-Bewegung | 12 FPS für gezeichnete Posen, sobald Rigs oder Sequenzen existieren |

## 7. Entscheidungen vor der Higgsfield-Produktion

**Entschieden am 2026-12-01:**

| | Entscheidung |
|---|---|
| E1 | Umbenennen in **TAROCKS OMEN** (Titel, App-Name, Doku); Klassen, Pfade und Paket-ID bleiben, damit keine Speicherstände wandern müssen |
| E2 | Der Narr ist die **Spielerfigur**: er steht vor der Bühne, reagiert auf jede Legung und ist der Reisende der Weltkarte; keine Regeländerung |
| E3 | Gesicht **eigenständig überarbeiten** (Narr und betroffene Boss-Figuren) |

Noch offen: E4 bis E6.


- **E1 · Name**: „TARTOT“ beibehalten oder auf „TAROCKS OMEN“ umbenennen
  (Titel, App-Name, Paket-ID, Doku)?
- **E2 · Rolle des Narren im Vertical Slice**: eine der drei Möglichkeiten:
  1. Spielerfigur und Erzähler: steht vor der Bühne und reagiert auf jede
     Legung, die Reise des Narren ist die Weltkarte;
  2. Gegner und Lehrmeister: ein Einführungskampf gegen den Narren, ohne neue
     Regeln, mit einem Gegnereintrag „Der Narr“ in C# und GDScript;
  3. nur die Karte: Karte und Animation beim Ausspielen, Testkampf gegen
     einen bestehenden Boss.
- **E3 · Eigenständiges Gesicht**: Charakterblatt des Narren (und der
  betroffenen Boss-Figuren) so überarbeiten, dass keine Ähnlichkeit zu
  bekannten Figuren bleibt, zum Beispiel mit Gesichtsfarbe Pergament statt
  Schwarz, Augenform, Nase, Schellenkappe statt Ohren-Silhouette.
- **E4 · Animationstechnik**: Cutout-Rig in Blender (Teile aus
  Higgsfield-Einzelbildern, 12 FPS gerendert, Atlas mit Ankern)
  **empfohlen**, statt Video-zu-Sprite oder weiter nur Shader-Verformung.
- **E5 · Budget**: Higgsfield-Credits je Figur. Ein Kostenvoranschlag folgt
  nach E2 und E3 mit `estimate_image_cost`/`estimate_video_cost`; es wird
  nichts generiert, solange er nicht freigegeben ist.
- **E6 · Zielgerät** für die 60-FPS-Messung, also das Android-Modell, auf dem
  getestet wird.

## 8. Weg zum Narren als Qualitätsreferenz (M2–M3)

1. E1 bis E6 klären.
2. Werkzeuge wieder einrichten: Godot 4.7.2 mit Export-Templates und
   Blender 4.x (Headless). Dann die vorhandenen Tests erneut ausführen
   (Ausgangslage belegen).
3. `docs/ART_BIBLE.md` und `docs/ANIMATION_SPEC.md` (M1), abgeleitet aus
   Boss-Blättern, Kartenrahmen und Palette.
4. Character-Briefing `data/arcana/major_0.json` und
   `assets/source/narr/BRIEFING.md`.
5. Higgsfield (nach Freigabe):
   - Element „Der Narr“ aus dem überarbeiteten Blatt anlegen;
   - Teile-Blatt (Kopf, Kappe, Rumpf, Arme, Hände, Beine, Bündel, Hund)
     auf neutralem Grund erzeugen;
   - kurze Bewegungsreferenzen je Zustand.
6. Blender: Cutout-Rig aus den Teilen, Aktionen IDLE, ANTICIPATION, ATTACK_1,
   ATTACK_2, HIT, VICTORY und je nach E2 SPAWN, PHASE_CHANGE und DEFEATED.
   Ein Skript rendert sie bei 12 FPS mit Alpha und schreibt Atlas plus JSON
   (Anker, Ereignis-Frames).
7. Godot:
   - `FigurZustand` und `Tempo` bauen;
   - Atlas-Abspieler mit Ereignissen;
   - Narr-Testkampf als startbare Szene;
   - Animation beim Ausspielen der Narr-Karte;
   - Sieg, Niederlage und Belohnung.
8. Tests:
   - Zustandsmaschine und Ereignisse;
   - Asset-Validierung;
   - Narr-Slice von Anfang bis Ende;
   - Bildschirmfotos und Film neben den Referenzen.
9. APK bauen und auf dem Zielgerät messen.
