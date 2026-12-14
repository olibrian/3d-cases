# KI-reproduzierbare Gehäuse-Spezifikation – Raspberry Pi (+40 mm Zusatzraum)

## 1. Ziel & Workflow

* **Ziel:** 3D-druckbares, zweigeteiltes Gehäuse (Bodenwanne + Deckel) für einen **Raspberry Pi** (`85.0 × 56.0 mm` PCB-Referenz, Standard-M2.5-Lochabstand `58.0 × 49.0 mm`) mit **+40 mm (+4 cm) Zusatzraum** für Zusatzhardware, Module oder Kabelmanagement.
* **Reproduzierbarkeit:** Parametrisches, codebasiertes CAD (z. B. OpenSCAD, Einheiten in **mm**), alle Masse und Toleranzen als Variablen oben im Skript, Export als **STL** oder **3MF**, getrennter Druck von Boden und Deckel.
* **Raumaufteilung:** **+40 mm Zusatzraum** (`extra_length = 40.0`) und **keine Zwischenwand** / kein Trennsteg im Innenraum, damit ein durchgehender Raum entsteht (optional mit Montagepfosten im hinteren Bereich).

## 2. Hardware-, Gehäuse- & Erweiterungsmasse

* **Platine (Standard-Referenz):** `85.0 mm` Länge × `56.0 mm` Breite, PCB-Dicke ca. `1.5–1.6 mm`, vier Montagepunkte im Abstand `58.0 × 49.0 mm`.
* **Erweiterung:** `+40.0 mm` (`extra_length = 40.0`) zusätzlicher Platzbedarf.
* **Gesamthöhe:** `40.0 mm` (`total_height = 40.0`) inkl. Boden und Deckel (mit Deckel-Einsteckrand).

## 3. Wandstärken, Passungen & Montage

* **Wandstärke:** `2.4 mm`, **Bodenstärke:** `2.4 mm`, **Deckelstärke:** `2.0 mm`, **Aussenradius:** `4.0 mm`.
* **Deckelpassung (`clearance`):** `0.35 mm` mit umlaufendem Einsteckrand in die Bodenwanne.
* **Pi-Montage:** Vier Standoffs (`standoff_h = 5.0 mm`, `standoff_od = 5.5 mm`) mit Zentrierstiften (`pin_od = 2.2 mm`) im Raster `58.0 × 49.0 mm`; optional einfache Montagepfosten im Zusatzbereich (`aux_post_height = 6.0 mm`, `0` = aus).

## 4. Durchbrüche, Anschlüsse & Lüftung

* **USB-C-Anschluss (durchgehend):** Ausschnitt ca. `11.2 mm` breit × `5.6 mm` hoch, komplett durch die gesamte Wand geschnitten (kein dünner Reststeg).
* **RJ45-Netzwerk-Interface (durchgehend):** Ausschnitt ca. `17.6 mm` breit × `15.2 mm` hoch, komplett durch die gesamte Wand geschnitten (kein dünner Reststeg) und mit ausreichend Abstand zu benachbarten Lüftungsschlitzen.
* **Lüftungsschlitze (durchgehend):** Durchgehende Schlitze oben im Deckel sowie an den Seitenwänden, komplett durch die jeweiligen Wände (und ggf. den Deckel-Einsteckrand) geschnitten.

## 5. Handhabungs- & Druckhinweise

* **Druck:** Bodenwanne (`part = "base"`) und Deckel (`part = "lid"`) getrennt und flach auf dem Druckbett ausrichten; nach dem Export die Schichtvorschau im Slicer auf durchgängige Öffnungen prüfen.
* **Material & Toleranzen:** Toleranzen (`clearance`, `usbc_width`/`usbc_height`, `rj45_width`/`rj45_height`) bei Bedarf in kleinen Schritten nachjustieren; für wärmere Elektronik PETG oder ABS/ASA statt reinem PLA in Betracht ziehen.

## Wiederverwendbarer Prompt-Baustein für eine KI

> Erstelle ein vollständiges, fehlerfreies OpenSCAD-Skript (in mm, ohne Syntaxfehler) für ein zweigeteiltes 3D-Druck-Gehäuse (`part = "both" | "base" | "lid"`) für einen **Raspberry Pi** (`85.0 × 56.0 mm`, M2.5-Lochabstand `58.0 × 49.0 mm`) mit **+40 mm Zusatzraum** (`extra_length = 40.0`) und **40.0 mm Gesamthöhe** (`total_height = 40.0`).
> **Anforderungen:**
>
> 1. **Keine Zwischenwand** im Innenraum (durchgehender Raum inklusive +40 mm Erweiterung; optionale Montagepfosten `aux_post_height = 6.0`, `0` = aus).
>
> 2. **Wandstärke** `2.4 mm`, **Bodenstärke** `2.4 mm`, **Deckelstärke** `2.0 mm`, **Aussenradius** `4.0 mm`, **Deckelspiel** `0.35 mm`, Pi-Standoffs (`standoff_h = 5.0`, `standoff_od = 5.5`, `pin_od = 2.2`) bei `58.0 × 49.0 mm`.
>
> 3. **Garantiert durchgehender USB-C-Ausschnitt** (`usbc_width = 11.2`, `usbc_height = 5.6`) und **garantiert durchgehender RJ45-Ausschnitt** (`rj45_width = 17.6`, `rj45_height = 15.2`), jeweils mit ausreichendem Überstand durch die gesamte Wand geschnitten und mit Abstand zu den Lüftungsschlitzen.
>
> 4. **Garantiert durchgehende Lüftungsschlitze** im Deckel sowie an den Seitenwänden (inklusive Aussparung im Deckel-Einsteckrand, falls überlappend).