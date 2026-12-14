# 3D-gedruckte Gehäuse

Parametrische OpenSCAD-Modelle und Spezifikationen für zwei 3D-druckbare
Elektronikgehäuse. Maße und Passungen sind in Millimetern angegeben.

## Projekte

### NiceMCU32S-DEV_2.8IPS mit 2,8"-Touchscreen

- [`iot-screen.scad`](iot-screen.scad): parametrisches Modell für Bodenwanne
  und Deckel; `part` kann auf `both`, `base` oder `lid` gesetzt werden.
- [`iot-screen-spec.md`](iot-screen-spec.md): Hardwaremaße, Anforderungen,
  Toleranzen und Druckhinweise.
- [`iot-screen.stl`](iot-screen.stl): vorgerenderter STL-Export.

### Raspberry-Pi-Gehäuse mit Zusatzraum

- [`raspi-case.scad`](raspi-case.scad): parametrisches Modell für Bodenwanne
  und Deckel; `part` kann auf `both`, `base` oder `lid` gesetzt werden.
- [`raspi-case-spec.md`](raspi-case-spec.md): Hardwaremaße, Anforderungen,
  Toleranzen und Druckhinweise.
- [`raspi-case.stl`](raspi-case.stl): vorgerenderter STL-Export.

## STL-Dateien selbst erzeugen

Die Modelle lassen sich mit [OpenSCAD](https://openscad.org/) öffnen. Für
getrennte Druckteile `part` im jeweiligen SCAD-Modell auf `base` oder `lid`
setzen und Bodenwanne und Deckel einzeln als STL exportieren. Die voreingestellte
Ansicht `both` zeigt beide Teile nebeneinander.

Nach dem Export die Passung und die Durchgängigkeit der Öffnungen in der
Schichtvorschau des Slicers prüfen. Vor dem Drucken die Maße der eigenen
Hardware kontrollieren; Fertigungstoleranzen können Anpassungen erfordern.

## Lizenz

Alle Inhalte dieses Repositories werden unter
[CC0 1.0 Universal](LICENSE) veröffentlicht. Soweit rechtlich möglich, werden
Urheber- und verwandte Rechte daran aufgegeben. CC0 gewährt keine Marken- oder
Patentrechte und enthält keine Gewährleistung; siehe die vollständigen
Lizenzbedingungen in [`LICENSE`](LICENSE).
