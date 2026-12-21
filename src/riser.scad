/* [Output] */
// Number of full-height risers in the export.
riser_copies = 1; // [1:4]

/* [Rack Foot] */
// Outside radius, assuming the measured 14.7 mm square bounds a quarter circle.
foot_outer_radius = 14.7;
foot_thickness = 2.56;
foot_sweep = 90;

/* [Riser] */
lift = 9;
diameter = 28;
socket_depth = 4;
// Groove width below the flared opening.
groove_width = 1.86;
// Flare at the mouth, in mm per side.
lead_in = 0.35;
lead_in_depth = 0.8;

/* [Hidden] */
$fn = 128;
overcut = 0.02;
mid_radius = foot_outer_radius - foot_thickness / 2;
// Center the puck on the midpoint of the chord between the arc ends.
center_offset = mid_radius * cos(foot_sweep / 2);

// Reuse the curved slot's radial cross-section for each tangent exit.
module straight_exit(profile) {
    translate([0, overcut, 0])
        rotate([90, 0, 0])
            linear_extrude(height = diameter + overcut)
                polygon(profile);
}

module socket() {
    half_width = groove_width / 2;
    inner = mid_radius - half_width;
    outer = mid_radius + half_width;
    top = lift + socket_depth;
    shoulder = top - lead_in_depth;
    profile = [
        [inner, lift], [outer, lift],
        [outer, shoulder], [outer + lead_in, top],
        [outer + lead_in, top + overcut],
        [inner - lead_in, top + overcut],
        [inner - lead_in, top], [inner, shoulder]
    ];

    assert(half_width > 0, "The slot must have a positive width.");
    assert(inner > lead_in, "The slot must stay clear of the rotation axis.");
    translate([-center_offset, 0, 0])
        rotate([0, 0, -foot_sweep / 2]) {
            rotate_extrude(angle = foot_sweep) polygon(profile);
            straight_exit(profile);
            rotate([0, 0, foot_sweep])
                mirror([0, 1, 0]) straight_exit(profile);
        }
}

module riser() {
    assert(socket_depth > lead_in_depth && lead_in_depth > 0);
    assert(foot_sweep > 0 && foot_sweep <= 180);
    difference() {
        cylinder(d = diameter, h = lift + socket_depth);
        socket();
    }
}

columns = ceil(sqrt(riser_copies));
spacing = diameter + 3;
for (i = [0 : riser_copies - 1]) {
    translate([(i % columns) * spacing, floor(i / columns) * spacing, 0])
        riser();
}
