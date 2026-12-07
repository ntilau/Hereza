// Hereza — RISC-V Server enclosure (parametric OpenSCAD)
// Reference design for K3-CoM260 Developer Kit + 2x M.2 NVMe SSDs
// License: CERN-OHL v2 Strongly Reciprocal (see root LICENSE)

// ----------------------------------------------------------------
// Adjustable parameters
// ----------------------------------------------------------------

// Baseboard (carrier) dimensions from K3-CoM260 datasheet
baseboard_x = 100;   // mm
baseboard_y = 70;    // mm
baseboard_z = 2;     // PCB thickness (estimate)

// SoM module dimensions
som_x = 69.6;        // mm
som_y = 45.0;        // mm
som_z = 1.2;         // mm

// Enclosure wall / clearances
wall = 2.0;          // wall thickness
clear = 1.0;         // clearance around baseboard
lid_z = 4.0;         // lid thickness
bottom_z = 4.0;      // bottom thickness

// Enclosure overall size (baseboard + clearances + walls)
enclosure_x = baseboard_x + 2*clear + 2*wall;
enclosure_y = baseboard_y + 2*clear + 2*wall;
enclosure_z = bottom_z + baseboard_z + som_z + clear + lid_z;

// Mounting holes (M3 standoffs, estimate positions — verify against carrier)
mount_hole_dia = 3.2;
mount_margin = 8;

// SSD cutouts on top lid (M.2 2280 + 2230)
ssd_2280_x = 22;
ssd_2280_y = 80;
ssd_2230_x = 22;
ssd_2230_y = 30;

// Fan cutout (rear)
fan_dia = 40;

// Power jack cutout (rear)
jack_dia = 5.5;
jack_h = 8;

// ----------------------------------------------------------------
// Modules
// ----------------------------------------------------------------

module mounting_hole(x, y) {
    translate([x, y, 0])
    rotate([90, 0, 0])
    cylinder(h = enclosure_z + 2, d = mount_hole_dia, center = true, $fn = 32);
}

module ssd_cutout(x, y, w, d) {
    translate([x - w/2, y - d/2, bottom_z])
    cube([w, d, enclosure_z - bottom_z]);
}

module power_jack_cutout(x, y) {
    translate([x, y, bottom_z + baseboard_z/2])
    rotate([90, 0, 0])
    cylinder(h = wall + 4, d = jack_dia, center = true, $fn = 16);
}

module fan_cutout(x, y) {
    translate([x - fan_dia/2, y - fan_dia/2, bottom_z + baseboard_z + som_z/2])
    cube([fan_dia, fan_dia, lid_z]);
}

// ----------------------------------------------------------------
// Base tray (holds baseboard + SoM)
// ----------------------------------------------------------------

module base_tray() {
    difference() {
        // Outer block
        translate([0, 0, 0])
        cube([enclosure_x, enclosure_y, bottom_z + baseboard_z + som_z + clear]);

        // Inner cavity for baseboard
        translate([wall, wall, bottom_z])
        cube([baseboard_x + 2*clear, baseboard_y + 2*clear, baseboard_z + som_z + clear]);

        // Mounting holes (4 corners)
        mounting_hole(mount_margin, mount_margin);
        mounting_hole(enclosure_x - mount_margin, mount_margin);
        mounting_hole(mount_margin, enclosure_y - mount_margin);
        mounting_hole(enclosure_x - mount_margin, enclosure_y - mount_margin);
    }
}

// ----------------------------------------------------------------
// Lid (with SSD cutouts, fan cutout, power jack cutout)
// ----------------------------------------------------------------

module lid() {
    difference() {
        translate([0, 0, bottom_z + baseboard_z + som_z + clear])
        cube([enclosure_x, enclosure_y, lid_z]);

        // SSD 2280 cutout (top side, toward front)
        ssd_cutout(enclosure_x/2 - 30, enclosure_y/2 + 20, ssd_2280_x, ssd_2280_y);

        // SSD 2230 cutout (top side, toward rear)
        ssd_cutout(enclosure_x/2 + 30, enclosure_y/2 + 10, ssd_2230_x, ssd_2230_y);

        // Fan cutout (rear wall area on lid)
        fan_cutout(enclosure_x - 20, 20);

        // Power jack cutout (rear)
        power_jack_cutout(15, enclosure_y/2);

        // Mounting holes (clearance for screws through lid)
        translate([mount_margin, mount_margin, bottom_z + baseboard_z + som_z + clear])
        cylinder(h = lid_z, d = mount_hole_dia, center = true, $fn = 16);
        translate([enclosure_x - mount_margin, mount_margin, bottom_z + baseboard_z + som_z + clear])
        cylinder(h = lid_z, d = mount_hole_dia, center = true, $fn = 16);
        translate([mount_margin, enclosure_y - mount_margin, bottom_z + baseboard_z + som_z + clear])
        cylinder(h = lid_z, d = mount_hole_dia, center = true, $fn = 16);
        translate([enclosure_x - mount_margin, enclosure_y - mount_margin, bottom_z + baseboard_z + som_z + clear])
        cylinder(h = lid_z, d = mount_hole_dia, center = true, $fn = 16);
    }
}

// ----------------------------------------------------------------
// Render
// ----------------------------------------------------------------

// Uncomment one at a time to export individual parts

// base_tray();
// lid();

// Full assembly (base + lid, separated for visualization)
translate([0, 0, 0]) base_tray();
translate([enclosure_x + 10, 0, 0]) lid();

// ----------------------------------------------------------------
// Notes
// ----------------------------------------------------------------
// - Mounting hole positions are estimates; verify against the actual
//   carrier board before manufacturing.
// - Wall thickness of 2 mm is suitable for FDM 3D printing; reduce
//   for resin/SLA or increase for CNC.
// - Add ventilation slots as needed for thermal performance.
// - This is a reference design; the K3-CoM260 may have components
//   on both sides of the PCB that affect clearances.
