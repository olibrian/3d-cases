// ============================================================================
// Parametrisches Gehäuse: Separater ESP32 + separates CMT2300A-Modul
// Inkl. optionaler Lüftungswaben im Deckel & "OpenDTU"-Inschrift an der Seite
// ============================================================================

/* [Ansicht & Export] */
part = "both"; // ["both", "base", "lid"]
lid_preview_offset = 18;

/* [Gehäuse-Grundmaße (Innenmaße)] */
wall = 2.4;
bottom_thickness = 2.2;
top_thickness = 2.0;
corner_r = 4.0;
clearance = 0.6;
lid_overlap = 2.5;
lid_fit_gap = 0.25;

/* [ESP32-Modul] */
esp_len = 52.0;
esp_wid = 28.0;
esp_pcb_h = 1.6;
esp_comp_h = 10.0;
esp_standoff_h = 4.0;

/* [CMT2300A-Modul] */
cmt_len = 26.0;
cmt_wid = 18.0;
cmt_pcb_h = 1.6;
cmt_comp_h = 5.0;
cmt_standoff_h = 4.0;

/* [Layout & Kabelraum] */
gap_between_boards = 12.0;
side_margin = 6.0;
end_margin_usb = 5.0;
end_margin_ant = 8.0;

/* [USB-Aussparung (+Y Stirnseite ESP32)] */
usb_w = 13.0;
usb_h = 7.5;
usb_z_offset = 0.0;

/* [Antennenführung (-Y Stirnseite)] */
ant_mode = "slot"; // ["slot", "hole"]
ant_diameter = 6.5;
ant_slot_w = 4.0;
ant_slot_h = 5.0;
ant_z = 8.0;

/* [Lüftungswaben über dem ESP32 im Deckel] */
enable_vent_honeycomb = true;
hex_outer_d = 3.2;
hex_rib = 1.4;
vent_edge_margin = 3.5;

/* [Seiten-Inschrift "OpenDTU"] */
enable_side_label = true;
label_text = "OpenDTU";
// "emboss" = nach außen erhaben, "recess" = nach innen vertieft
label_mode = "recess"; // ["emboss", "recess"]
label_size = 6.5;        // Schrifthöhe (mm)
label_depth = 0.8;       // Reliefhöhe bzw. Vertiefungstiefe (mm)
label_z = 9.0;           // Höhe der Schriftmitte über Gehäuseboden-Unterkante (mm)
label_y_offset = 0.0;    // Versatz entlang der Seite (mm)

/* [Verschraubung (4 Eckdome)] */
screw_outer_d = 6.5;
screw_hole_d = 2.8;
screw_inset = 5.5;

$fn = 48;

// ----------------------------------------------------------------------------
// Berechnete Maße
// ----------------------------------------------------------------------------
max_board_w = max(esp_wid, cmt_wid);
inner_w = max_board_w + 2 * side_margin + 2 * clearance;
inner_l = esp_len + gap_between_boards + cmt_len + end_margin_usb + end_margin_ant + 2 * clearance;

max_top_reach = max(
    esp_standoff_h + esp_pcb_h + esp_comp_h,
    cmt_standoff_h + cmt_pcb_h + cmt_comp_h
);
inner_h = max_top_reach + 3.0;

outer_w = inner_w + 2 * wall;
outer_l = inner_l + 2 * wall;

y_ant_end = -inner_l / 2;
cmt_y_center = y_ant_end + end_margin_ant + clearance + cmt_len / 2;
esp_y_center = cmt_y_center + cmt_len / 2 + gap_between_boards + esp_len / 2;

vent_w = max(4.0, esp_wid - 2 * vent_edge_margin);
vent_l = max(4.0, esp_len - 2 * vent_edge_margin);
vent_y_center = esp_y_center;

// Begrenzte Vertiefungstiefe, damit die Restwand stabil bleibt
effective_recess_depth = min(label_depth, max(0.4, wall - 0.8));

// ----------------------------------------------------------------------------
// Hilfsmodule
// ----------------------------------------------------------------------------
module rounded_rect_2d(w, l, r) {
    rr = min(r, min(w, l) / 2 - 0.01);
    hull() {
        for (sx = [-1, 1]) {
            for (sy = [-1, 1]) {
                translate([sx * (w / 2 - rr), sy * (l / 2 - rr)]) {
                    circle(r = rr);
                }
            }
        }
    }
}

module screw_positions() {
    sx = inner_w / 2 - screw_inset;
    sy = inner_l / 2 - screw_inset;
    for (ix = [-1, 1]) {
        for (iy = [-1, 1]) {
            translate([ix * sx, iy * sy, 0]) {
                children();
            }
        }
    }
}

module standoff_pair(xc, yc, board_w, board_l, h) {
    dx = max(4.0, board_w / 2 - 2.5);
    dy = max(4.0, board_l / 2 - 2.5);
    for (ix = [-1, 1]) {
        for (iy = [-1, 1]) {
            translate([xc + ix * dx, yc + iy * dy, bottom_thickness]) {
                cylinder(h = h, d = 5.0);
                translate([0, 0, h]) {
                    cylinder(h = 1.4, d1 = 1.9, d2 = 1.6);
                }
            }
        }
    }
}

module esp_honeycomb_cutout(h) {
    pitch_x = hex_outer_d + hex_rib;
    pitch_y = (hex_outer_d + hex_rib) * sqrt(3) / 2;
    nx = floor(vent_w / pitch_x);
    ny = floor(vent_l / pitch_y);
    hex_r = hex_outer_d / sqrt(3);

    translate([0, vent_y_center, 0]) {
        for (ix = [-nx : nx]) {
            for (iy = [-ny : ny]) {
                x_pos = ix * pitch_x;
                y_pos = iy * pitch_y + ((abs(ix) % 2 == 1) ? pitch_y / 2 : 0);

                if (abs(x_pos) + hex_r <= vent_w / 2 && abs(y_pos) + hex_r <= vent_l / 2) {
                    translate([x_pos, y_pos, -0.5]) {
                        linear_extrude(height = h + 1.0) {
                            circle(r = hex_r, $fn = 6);
                        }
                    }
                }
            }
        }
    }
}

module side_label_3d(extrude_h) {
    // Auf der +X Seitenwand entlang der Y-Achse ausgerichtet
    translate([outer_w / 2, label_y_offset, label_z]) {
        rotate([90, 0, 90]) {
            linear_extrude(height = extrude_h, center = true) {
                text(
                    label_text,
                    size = label_size,
                    halign = "center",
                    valign = "center",
                    font = "Liberation Sans:style=Bold"
                );
            }
        }
    }
}

// ----------------------------------------------------------------------------
// Bodenwanne
// ----------------------------------------------------------------------------
module base_housing() {
    difference() {
        union() {
            linear_extrude(height = bottom_thickness + inner_h) {
                rounded_rect_2d(outer_w, outer_l, corner_r);
            }

            screw_positions() {
                translate([0, 0, bottom_thickness]) {
                    cylinder(h = inner_h, d = screw_outer_d);
                }
            }

            standoff_pair(0, cmt_y_center, cmt_wid, cmt_len, cmt_standoff_h);
            standoff_pair(0, esp_y_center, esp_wid, esp_len, esp_standoff_h);

            if (enable_side_label && label_mode == "emboss") {
                translate([label_depth / 2 - 0.05, 0, 0]) {
                    side_label_3d(label_depth + 0.1);
                }
            }
        }

        translate([0, 0, bottom_thickness]) {
            linear_extrude(height = inner_h + 1) {
                rounded_rect_2d(inner_w, inner_l, max(1.0, corner_r - wall));
            }
        }

        screw_positions() {
            translate([0, 0, -0.5]) {
                cylinder(h = bottom_thickness + inner_h + 1.5, d = screw_hole_d);
            }
        }

        usb_z_center = bottom_thickness + esp_standoff_h + esp_pcb_h + usb_z_offset;
        translate([0, outer_l / 2 - wall / 2, usb_z_center]) {
            cube([usb_w, wall + 2, usb_h], center = true);
        }

        if (ant_mode == "hole") {
            translate([0, -outer_l / 2 + wall / 2, bottom_thickness + ant_z]) {
                rotate([90, 0, 0]) {
                    cylinder(h = wall + 2, d = ant_diameter, center = true);
                }
            }
        } else {
            translate([0, -outer_l / 2 + wall / 2, bottom_thickness + ant_z]) {
                cube([ant_slot_w, wall + 2, ant_slot_h], center = true);
            }
        }

        if (enable_side_label && label_mode == "recess") {
            translate([-effective_recess_depth / 2 + 0.05, 0, 0]) {
                side_label_3d(effective_recess_depth + 0.1);
            }
        }
    }
}

// ----------------------------------------------------------------------------
// Deckel
// ----------------------------------------------------------------------------
module lid_housing() {
    collar_w = inner_w - 2 * lid_fit_gap;
    collar_l = inner_l - 2 * lid_fit_gap;
    collar_outer_w = collar_w + 2 * wall;
    collar_outer_l = collar_l + 2 * wall;

    difference() {
        union() {
            linear_extrude(height = top_thickness) {
                rounded_rect_2d(outer_w, outer_l, corner_r);
            }

            translate([0, 0, top_thickness]) {
                linear_extrude(height = lid_overlap) {
                    rounded_rect_2d(collar_outer_w, collar_outer_l, max(1.0, corner_r - lid_fit_gap));
                }
            }

            screw_positions() {
                translate([0, 0, top_thickness]) {
                    cylinder(h = lid_overlap, d = screw_outer_d);
                }
            }
        }

        translate([0, 0, top_thickness - 0.5]) {
            linear_extrude(height = lid_overlap + 1) {
                rounded_rect_2d(collar_w, collar_l, max(1.0, corner_r - wall - lid_fit_gap));
            }
        }

        screw_positions() {
            translate([0, 0, -0.5]) {
                cylinder(h = top_thickness + lid_overlap + 1, d = screw_hole_d + 0.4);
            }
        }

        if (enable_vent_honeycomb) {
            esp_honeycomb_cutout(top_thickness);
        }
    }
}

// ----------------------------------------------------------------------------
// Ausgabe
// ----------------------------------------------------------------------------
if (part == "base") {
    base_housing();
} else if (part == "lid") {
    lid_housing();
} else {
    base_housing();
    translate([0, 0, bottom_thickness + inner_h + lid_preview_offset]) {
        lid_housing();
    }
}