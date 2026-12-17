# KI-reproduzierbare Gehäuse-Spezifikation (Finalstand)

## 1. Ziel & Workflow
* **Ziel:** 3D-druckbares, zweigeteiltes Gehäuse (Bodenwanne + Deckel) für ein **NiceMCU32S-DEV_2.8IPS** (ESP32-D0WD-V3, ST7789, CST816D, CH340C) mit integriertem **2,8"-IPS-Touchscreen** (`HS-CT28QV-A082`, ST7789P3, 240×320).
* **Reproduzierbarkeit:** Parametrisches, codebasiertes CAD (z. B. OpenSCAD, Einheiten in **mm**), alle Masse und Toleranzen als Variablen oben im Skript, Export als **STL** oder **3MF**, getrennter Druck von Boden und Deckel.
* **Raumaufteilung:** **Kein Zusatzraum** (`extra_length = 0.0`) und **keine Zwischenwand** / kein Trennsteg im Innenraum.

## 2. Hardware- & Modulmasse
* **Platine (NiceMCU32S-DEV_2.8IPS):** `85.5 mm` Länge (entlang X) × `50.0 mm` Breite (entlang Y), PCB-Dicke ca. `1.6 mm`, 4 Eck-Montagelöcher.
* **Display-Modul (`HS-CT28QV-A082`):**
  * Gesamtmodul (LCM/TP): `69.20 ± 0.2 mm` (W) × `50.00 ± 0.2 mm` (H) × `3.88 ± 0.1 mm` Gesamtdicke (`LCM 2.30 ± 0.1 mm`, `LENS 1.10 mm`, `FILM 0.40 mm`, `OCA 0.18 mm`).
  * Touch Viewing Area (`TP VA`): `58.00 mm` × `43.60 mm`.
  * LCD Active Area (`LCD AA`): `57.60 mm` × `43.20 mm`.
  * Unten am Modul sitzt ein `PI+FPC = 0.30 ± 0.2 mm`.
* **Bauhöhe:** Dynamisch an die reale Modul-Stapelhöhe (`module_stack_h`, Referenz `11.5 mm`, mindestens `board_thick + lcd_mod_thick`) plus Bodenstärke, Auflagehöhe (`support_h = 3.0 mm`), Luft über dem Display (`top_clearance = 0.35 mm`) und Deckelstärke angepasst.

## 3. Wandstärken, Passungen & Montage
* **Wandstärke:** `2.4 mm`, **Bodenstärke:** `2.4 mm`, **Deckelstärke:** `2.0 mm`, **Aussenradius:** `4.0 mm`.
* **Deckelpassung (`clearance`):** `0.25 mm` mit umlaufendem Einsteckrand in die Bodenwanne.
* **Board-Auflage & Zentrierung:** Zwei seitliche Auflageleisten unter dem Board sowie optional 4 kleine Eck-Zentrierstifte (`pin_od = 2.0 mm`, `pin_inset_x = 3.5 mm`, `pin_inset_y = 3.5 mm`).

## 4. Durchbrüche, Anschlüsse & Lüftung
* **USB-C-Anschluss (durchgehend):** An der **linken Seite (`-X`)**, seitlich versetzt in Richtung `-Y` (`usbc_y_offset = -10.5 mm`, anpassbar), Ausschnitt ca. `11.2 mm` breit × `5.6 mm` hoch, komplett durch die gesamte Wand geschnitten (kein dünner Reststeg).
* **Display-Ausschnitt im Deckel (durchgehend):** Querformat-Fenster (`lcd_win_length = 58.20 mm`, `lcd_win_width = 43.80 mm`, `lcd_x_offset = -3.0 mm`, `lcd_y_offset = 0.0 mm`) passend zu `TP VA` (`58.00 × 43.60 mm`) bzw. `LCD AA` (`57.60 × 43.20 mm`).
* **Seitliche Lüftungsschlitze (durchgehend):** An beiden Längsseiten (`-Y` und `+Y`) im mittleren/hinteren Bereich, komplett durch Aussenwand und ggf. überlappenden Deckel-Einsteckrand geschnitten, ohne den USB-C-Ausschnitt zu berühren.

## 5. Handhabungs- & Druckhinweise
* **Druck:** Bodenwanne und Deckel flach auf dem Druckbett ausrichten; nach dem Export die Schichtvorschau im Slicer auf durchgängige Öffnungen prüfen.
* **Display-Schutz:** Glas-Panel und Polarisator sind druck- und kratzempfindlich (Betriebstemperatur `-20 °C` bis `+70 °C`, Lagertemperatur `-30 °C` bis `+80 °C`, keine harten/trockenen Tücher auf dem Polarisator, FPC nicht quetschen).

---

## Wiederverwendbarer Prompt-Baustein für eine KI

> Erstelle ein vollständiges, fehlerfreies OpenSCAD-Skript (in mm, ohne Syntaxfehler) für ein zweigeteiltes 3D-Druck-Gehäuse (`part = "both" | "base" | "lid"`) für das Board **NiceMCU32S-DEV_2.8IPS** (`85.5 × 50.0 mm`, PCB `1.6 mm`) mit **2,8"-IPS-Display `HS-CT28QV-A082`** (`TP VA 58.00 × 43.60 mm`, `LCD AA 57.60 × 43.20 mm`, Gesamtdicke `3.88 mm`).
> **Anforderungen:**
> 1. **Kein Zusatzraum** (`extra_length = 0.0`) und **keine Zwischenwand** im Innenraum.
> 2. **Gesamthöhe** dynamisch aus `floor_thick` (`2.4`), `support_h` (`3.0`), `max(module_stack_h, board_thick + lcd_mod_thick)` (`module_stack_h = 11.5`, `lcd_mod_thick = 3.88`), `top_clearance` (`0.35`) und `lid_thick` (`2.0`) berechnen.
> 3. **Wandstärke** `2.4 mm`, **Eckenradius** `4.0 mm`, **Deckelspiel** `0.25 mm`, Auflageleisten unter dem Board sowie optionale 4 Eck-Zentrierstifte (`pin_od = 2.0`, `pin_inset = 3.5`).
> 4. **Durchgehender USB-C-Ausschnitt** links (`-X`), seitlich versetzt (`usbc_y_offset = -10.5`, `usbc_width = 11.2`, `usbc_height = 5.6`, `usbc_z_offset = 0.0`), sicher durch die gesamte Wand geschnitten.
> 5. **Durchgehendes Display-Fenster** im Deckel (`58.20 × 43.80 mm`, `lcd_x_offset = -3.0`, `lcd_y_offset = 0.0`).
> 6. **Durchgehende seitliche Lüftungsschlitze** an beiden Längsseiten (`-Y` und `+Y`) inklusive Aussparung im Deckel-Einsteckrand.