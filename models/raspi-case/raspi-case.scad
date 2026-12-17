// ============================================================================
// Parametrisches Raspberry-Pi-Gehäuse mit +40 mm Zusatzraum & 40 mm Höhe
// - Pi-Längsseite (85 mm) entlang X, Stirnseite (56 mm) entlang Y
// - USB-C auf der Längsseite (-Y), RJ45 auf der Stirnseite (+X)
// - Ohne Zwischenwand, durchgehende Ausschnitte & Lüftungsschlitze
// ============================================================================

// --- 1. Auswahl: Welchen Teil rendern? ("both", "base", "lid") ---
part = "both"; // ["both", "base", "lid"]

// --- 2. Grundmasse, Höhe & Erweiterung ---
pi_pcb_length = 85.0;       // Pi Längsseite (85 mm -> X-Richtung)
pi_pcb_width  = 56.0;       // Pi Stirnseite/Breite (56 mm -> Y-Richtung)
extra_length  = 40.0;       // +4 cm (40 mm) Zusatzraum auf der Längsseite
total_height  = 40.0;       // Gesamthöhe des geschlossenen Gehäuses in mm

wall          = 2.4;        // Wandstärke (ca. 2.4 mm)
floor_thick   = 2.4;        // Bodenstärke
lid_thick     = 2.0;        // Deckelstärke
clearance     = 0.35;       // Spiel für Passungen/Deckel (0.25 - 0.5 mm)
corner_r      = 4.0;        // Außenradius der Ecken

// --- 3. Pi-Montagebolzen (M2.5 / Standard Lochabstand: 58 x 49 mm) ---
hole_dx       = 58.0;       // Abstand X entlang der Längsseite
hole_dy       = 49.0;       // Abstand Y entlang der Stirnseite
standoff_h    = 5.0;        // Höhe der Standoffs unter dem PCB
standoff_od   = 5.5;        // Außendurchmesser Standoff
pin_od        = 2.2;        // Zentrierstift (für Ø2.7 mm Bohrung)
pcb_thick     = 1.5;        // Dicke der Platine

// --- 4. Anschlüsse: USB-C (Längsseite) & RJ45 (Stirnseite) ---
usbc_width         = 11.2;    // Ausschnittbreite USB-C (inkl. Stecker-Spiel)
usbc_height        = 5.6;     // Ausschnitthöhe USB-C
usbc_x_from_left   = 11.2;    // Abstand von linker PCB-Kante bis USB-C-Mitte

rj45_width         = 17.6;    // Ausschnittbreite RJ45 (entlang Y)
rj45_height        = 15.2;    // Ausschnitthöhe RJ45 (entlang Z)
rj45_y_offset      = 0.0;     // Y-Versatz relativ zur Pi-Mitte (0 = mittig an Stirnseite)

// --- 5. Zusatzraum (im verlängerten Bereich, ohne Zwischenwand) ---
aux_post_height    = 6.0;     // Montagepfosten im Zusatzbereich (0 = aus)

// --- 6. Lüftungsschlitze (Deckel & beide Längsseiten) ---
vent_slots         = 9;
vent_width         = 2.2;
vent_length        = 28.0;
vent_spacing       = 4.5;

side_vent_slots    = 11;      // Anzahl Schlitze pro Längsseite
side_vent_width    = 2.0;       // Schlitzbreite
side_vent_height   = 14.0;      // Schlitztiefe (vertikal)
side_vent_step     = 6.5;       // Abstand zwischen Schlitzen

// --- Abgeleitete Masse ---
inner_length       = pi_pcb_length + extra_length + 4.0; // Gesamtlänge innen (X)
inner_width        = pi_pcb_width + 3.0;                // Gesamtbreite innen (Y)

lid_rim_h          = 5.0;
base_wall_h        = max(12.0, total_height - floor_thick - lid_thick);

outer_length       = inner_length + 2 * wall; // Außenlänge (X)
outer_width        = inner_width + 2 * wall;  // Außenbreite (Y)

// Pi-Platine links im Gehäuse ausrichten, damit rechts +40 mm Zusatzraum bleiben
pi_center_x        = -outer_length / 2 + wall + (pi_pcb_length + 2.0) / 2;
pcb_left_x         = pi_center_x - pi_pcb_length / 2;
pcb_right_x        = pi_center_x + pi_pcb_length / 2;
pcb_top_z          = floor_thick + standoff_h + pcb_thick;

// Seitliche Lüftungsschlitze auf den Längsseiten (-Y / +Y)
side_z_center      = floor_thick + (base_wall_h - lid_rim_h) * 0.50;
side_x_start       = pcb_left_x + usbc_x_from_left + usbc_width / 2 + 8.0;

$fn = 36;

// --- Hilfsmodul: Abgerundetes Rechteck ---
module rounded_rect_2d(l, w, r) {
    rr = min(r, min(l, w) / 2 - 0.01);
    offset(r = rr)
        square([l - 2 * rr, w - 2 * rr], center = true);
}

// --- Hilfsmodul: Durchgehende Lüftungsschlitze an beiden Längsseiten (-Y und +Y) ---
module side_vent_cuts() {
    for (i = [0 : side_vent_slots - 1]) {
        sx = side_x_start + i * side_vent_step;
        if (sx < outer_length / 2 - wall - 4.0) {
            // Vordere/untere Längsseite (-Y) komplett durchschneiden
            translate([sx, -outer_width / 2 + wall / 2 - 1.0, side_z_center])
                cube([side_vent_width, wall + 10.0, side_vent_height], center = true);
            // Hintere/obere Längsseite (+Y) komplett durchschneiden
            translate([sx, outer_width / 2 - wall / 2 + 1.0, side_z_center])
                cube([side_vent_width, wall + 10.0, side_vent_height], center = true);
        }
    }
}

// --- Bodenwanne ---
module case_base() {
    difference() {
        union() {
            difference() {
                linear_extrude(height = floor_thick + base_wall_h)
                    rounded_rect_2d(outer_length, outer_width, corner_r);

                // Durchgehender Innenraum ohne Zwischenwand
                translate([0, 0, floor_thick])
                    linear_extrude(height = base_wall_h + 1)
                        rounded_rect_2d(inner_length, inner_width, max(1.0, corner_r - wall));

                // Aussparung oben innen für den Einsteckrand des Deckels
                translate([0, 0, floor_thick + base_wall_h - lid_rim_h])
                    linear_extrude(height = lid_rim_h + 1)
                        rounded_rect_2d(inner_length + 0.8, inner_width + 0.8, max(1.0, corner_r - wall + 0.4));
            }

            // Pi-Standoffs (58 x 49 mm)
            for (sx = [-hole_dx / 2, hole_dx / 2]) {
                for (sy = [-hole_dy / 2, hole_dy / 2]) {
                    translate([pi_center_x + sx, sy, floor_thick]) {
                        cylinder(h = standoff_h, d = standoff_od);
                        cylinder(h = standoff_h + 1.4, d = pin_od);
                    }
                }
            }

            // Optionale Montagepfosten im rechten +40mm-Zusatzbereich
            if (aux_post_height > 0 && extra_length >= 20) {
                aux_x = outer_length / 2 - wall - extra_length / 2;
                for (ay = [-inner_width * 0.28, inner_width * 0.28]) {
                    translate([aux_x, ay, floor_thick])
                        cylinder(h = min(aux_post_height, base_wall_h - lid_rim_h - 2.0), d = 5.0);
                }
            }
        }

        // --- Durchgehender Ausschnitt 1: USB-C auf der Längsseite (-Y) ---
        usbc_x = pcb_left_x + usbc_x_from_left;
        usbc_z = pcb_top_z + usbc_height / 2 - 0.5;
        translate([usbc_x, -outer_width / 2 + wall / 2 - 1.0, usbc_z])
            cube([usbc_width, wall + 10.0, usbc_height], center = true);

        // --- Durchgehender Ausschnitt 2: RJ45 auf der Stirnseite (+X) ---
        // Hinweis: Da der +40mm-Zusatzbereich in +X liegt, schneidet dieser Kanal
        // durch die rechte Stirnwand (+X) des Gehäuses frei nach aussen.
        rj45_z = pcb_top_z + rj45_height / 2 - 0.5;
        translate([outer_length / 2 - wall / 2 + 1.0, rj45_y_offset, rj45_z])
            cube([wall + 10.0, rj45_width, rj45_height], center = true);

        // --- Durchgehende Lüftungsschlitze auf den Längsseiten ---
        side_vent_cuts();
    }
}

// --- Deckel ---
module case_lid() {
    rim_l = inner_length - 2 * clearance;
    rim_w = inner_width - 2 * clearance;

    difference() {
        union() {
            linear_extrude(height = lid_thick)
                rounded_rect_2d(outer_length, outer_width, corner_r);

            translate([0, 0, lid_thick])
                difference() {
                    linear_extrude(height = lid_rim_h)
                        rounded_rect_2d(rim_l, rim_w, max(1.0, corner_r - wall - clearance));
                    translate([0, 0, -0.1])
                        linear_extrude(height = lid_rim_h + 0.2)
                            rounded_rect_2d(rim_l - 2 * wall, rim_w - 2 * wall, max(0.8, corner_r - 2 * wall - clearance));
                }
        }

        // Durchgehende Lüftungsschlitze oben im Deckel
        total_span = (vent_slots - 1) * vent_spacing;
        x_center = outer_length / 2 - wall - min(extra_length / 2, inner_length * 0.25);
        for (i = [0 : vent_slots - 1]) {
            x_pos = x_center - total_span / 2 + i * vent_spacing;
            translate([x_pos, 0, -1.0])
                cube([vent_width, vent_length, lid_thick + lid_rim_h + 2.0], center = true);
        }

        // Aussparung im Einsteckrand für die Längsseiten-Schlitze (-Y / +Y)
        for (i = [0 : side_vent_slots - 1]) {
            sx = side_x_start + i * side_vent_step;
            if (sx < outer_length / 2 - wall - 4.0) {
                translate([sx, -outer_width / 2 + wall / 2 - 1.0, lid_thick + lid_rim_h / 2])
                    cube([side_vent_width + 0.4, wall + 10.0, lid_rim_h + 1.0], center = true);
                translate([sx, outer_width / 2 - wall / 2 + 1.0, lid_thick + lid_rim_h / 2])
                    cube([side_vent_width + 0.4, wall + 10.0, lid_rim_h + 1.0], center = true);
            }
        }
    }
}

// --- Ausgabe ---
if (part == "base") {
    case_base();
} else if (part == "lid") {
    case_lid();
} else {
    case_base();
    translate([0, outer_width + 12, 0])
        case_lid();
}