// ============================================================================
// Parametrisches Gehäuse für NiceMCU32S-DEV_2.8IPS mit Display HS-CT28QV-A082
// - Ohne Zusatzraum (extra_length = 0.0) und ohne Zwischenwand
// - Gesamthöhe dynamisch an die reale Bauhöhe angepasst
// - Durchgehender, seitlich versetzter USB-C-Ausschnitt links (-X) bei y = -10.5
// - Display-Ausschnitt im Deckel: TP VA 58.20 x 43.80 mm (AA 57.60 x 43.20 mm)
// - Durchgehende Lüftungsschlitze auf beiden Längsseiten (-Y / +Y)
// ============================================================================

// --- 1. Auswahl: Welchen Teil rendern? ("both", "base", "lid") ---
part = "both"; // ["both", "base", "lid"]

// --- 2. Board-, Display-Schichtmasse & reale Bauhöhe ---
board_length    = 85.5;        // Board-Länge (X-Richtung, 85.5 mm)
board_width     = 50.0;        // Board-Breite (Y-Richtung, 50.0 mm)
extra_length    = 0.0;         // Kein Zusatzraum (0 mm)

lcd_mod_thick   = 3.88;        // Gesamtdicke Display-Modul (3.88 +- 0.1 mm)
module_stack_h  = 11.5;        // Gemessene Gesamthöhe Board + Display/Touch (mm)
top_clearance   = 0.35;        // Luft zwischen Display-Oberkante und Deckel-Innenseite

wall            = 2.4;         // Wandstärke (ca. 2.4 mm)
floor_thick     = 2.4;         // Bodenstärke
lid_thick       = 2.0;         // Deckelstärke
clearance       = 0.25;        // Passungsspiel für Deckel
corner_r        = 4.0;         // Außenradius der Ecken

// --- 3. Board-Auflage & Eck-Zentrierstifte ---
support_h       = 3.0;         // Auflagehöhe unter dem Board (mm)
board_thick     = 1.6;         // PCB-Dicke (mm)
add_corner_pins = true;        // Kleine Zentrierstifte an den 4 Ecken
pin_od          = 2.0;         // Stiftdurchmesser (ggf. mit Messschieber prüfen)
pin_inset_x     = 3.5;         // Abstand von der linken/rechten Board-Kante
pin_inset_y     = 3.5;         // Abstand von der vorderen/hinteren Board-Kante

// --- 4. Display-Ausschnitt im Deckel (HS-CT28QV-A082: TP VA 58.00 x 43.60 mm) ---
lcd_win_length  = 58.20;       // TP VA 58.00 mm (+0.20 mm Spiel; LCD AA = 57.60 mm)
lcd_win_width   = 43.80;       // TP VA 43.60 mm (+0.20 mm Spiel; LCD AA = 43.20 mm)
lcd_x_offset    = -3.0;        // X-Versatz relativ zur Board-Mitte
lcd_y_offset    = 0.0;         // Y-Versatz relativ zur Board-Mitte

// --- 5. Durchgehender, seitlich versetzter USB-C-Anschluss (linke Seite -X) ---
usbc_width      = 11.2;        // Ausschnittbreite entlang Y inkl. Stecker-Spiel
usbc_height     = 5.6;         // Ausschnitthöhe entlang Z
usbc_y_offset   = 10.5;       // Seitlicher Versatz in Richtung -Y (mm)
usbc_z_offset   = 0.0;         // Höhen-Feinjustierung (mm, + = höher, - = tiefer)

// --- 6. Lüftungsschlitze (vordere & hintere Längsseiten -Y / +Y) ---
side_vent_slots  = 8;
side_vent_width  = 2.0;
side_vent_step   = 6.5;

// --- Abgeleitete Masse ---
inner_length    = board_length + extra_length + 2.5;
inner_width     = board_width + 2.5;

effective_stack_h = max(module_stack_h, board_thick + lcd_mod_thick);
module_top_z    = floor_thick + support_h + effective_stack_h;
inner_wall_h    = module_top_z - floor_thick + top_clearance;

lid_rim_h       = min(4.0, max(2.0, inner_wall_h * 0.35));
base_wall_h     = inner_wall_h;
total_height    = floor_thick + base_wall_h + lid_thick;

outer_length    = inner_length + 2 * wall;
outer_width     = inner_width + 2 * wall;

board_center_x  = 0.0;
board_top_z     = floor_thick + support_h + board_thick;

side_vent_height = max(4.0, base_wall_h - lid_rim_h - 3.0);
side_z_center    = floor_thick + (base_wall_h - lid_rim_h) * 0.50;
side_x_start     = -board_length / 2 + 16.0;

$fn = 36;

// --- Hilfsmodul: Abgerundetes Rechteck ---
module rounded_rect_2d(l, w, r) {
    rr = min(r, min(l, w) / 2 - 0.01);
    offset(r = rr)
        square([l - 2 * rr, w - 2 * rr], center = true);
}

// --- Hilfsmodul: Durchgehende Lüftungsschlitze (-Y und +Y) ---
module side_vent_cuts() {
    for (i = [0 : side_vent_slots - 1]) {
        sx = side_x_start + i * side_vent_step;
        if (sx < outer_length / 2 - wall - 4.0) {
            translate([sx, -outer_width / 2 + wall / 2 - 1.0, side_z_center])
                cube([side_vent_width, wall + 10.0, side_vent_height], center = true);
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

                translate([0, 0, floor_thick])
                    linear_extrude(height = base_wall_h + 1)
                        rounded_rect_2d(inner_length, inner_width, max(1.0, corner_r - wall));

                translate([0, 0, floor_thick + base_wall_h - lid_rim_h])
                    linear_extrude(height = lid_rim_h + 1)
                        rounded_rect_2d(inner_length + 0.8, inner_width + 0.8, max(1.0, corner_r - wall + 0.4));
            }

            // Auflageleisten unter dem Board
            for (sy = [-board_width / 2 + 3.0, board_width / 2 - 3.0]) {
                translate([board_center_x, sy, floor_thick + support_h / 2])
                    cube([board_length - 6.0, 4.0, support_h], center = true);
            }

            // 4 Eck-Zentrierstifte
            if (add_corner_pins) {
                for (dx = [-board_length / 2 + pin_inset_x, board_length / 2 - pin_inset_x]) {
                    for (dy = [-board_width / 2 + pin_inset_y, board_width / 2 - pin_inset_y]) {
                        translate([board_center_x + dx, dy, floor_thick]) {
                            cylinder(h = support_h, d = max(pin_od + 2.0, 4.2));
                            cylinder(h = support_h + 1.2, d = pin_od);
                        }
                    }
                }
            }
        }

        // --- Durchgehender, seitlich versetzter USB-C-Ausschnitt links (-X) ---
        usbc_z = board_top_z + usbc_height / 2 - 0.5 + usbc_z_offset;
        translate([-outer_length / 2 + wall / 2 - 1.0, usbc_y_offset, usbc_z])
            cube([wall + 10.0, usbc_width, usbc_height], center = true);

        // --- Durchgehende Lüftungsschlitze (-Y und +Y) ---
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

        // Durchgehendes Display-Fenster im Deckel (TP VA 58.20 x 43.80 mm)
        translate([board_center_x + lcd_x_offset, lcd_y_offset, lid_thick / 2])
            cube([lcd_win_length, lcd_win_width, lid_thick + 2.0], center = true);

        // Aussparung im Einsteckrand für seitliche Lüftungsschlitze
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