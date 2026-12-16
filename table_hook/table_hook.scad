// Table-apron headphone hook. Dimensions are in millimeters.
// The part is oriented to print flat on its side.
apron_thickness = 22;
fit_clearance = 0.5;
front_slot_bottom = 25.5;
front_slot_height = 12;
front_slot_depth = 5;
back_slot_bottom = 55;
back_slot_height = 3;
back_slot_depth = 6;

clip_width = 30;
wall = 2.4;
catch_projection = 2.5;
slot_clearance = 0.3;
band_width = 25;
band_clearance = 1;
hook_thickness = 5;
hook_headroom = 15;
hook_curve_drop = 4;
lip_thickness = 2;
lip_rise = 3;

half_apron = (apron_thickness + fit_clearance) / 2;
front_catch_bottom = front_slot_bottom + slot_clearance;
back_catch_bottom = back_slot_bottom + slot_clearance;
front_catch_height = min(5, front_slot_height - 2 * slot_clearance);
back_catch_height = back_slot_height - 2 * slot_clearance;
hook_back = half_apron + wall;
neck_front = hook_back - wall;
hook_front = neck_front - band_width - band_clearance;
neck_bottom = -hook_headroom - hook_curve_drop - hook_thickness / 2;

assert(apron_thickness > 0 && fit_clearance >= 0);
assert(wall > 0 && wall < apron_thickness / 2 && clip_width > 0 && hook_thickness > 0);
assert(band_width > 0 && band_clearance >= 0);
assert(hook_headroom > max(wall, lip_rise));
assert(hook_curve_drop > 0 && lip_thickness > 0 && lip_rise > 0);
assert(catch_projection > 0 && catch_projection < min(front_slot_depth, back_slot_depth));
assert(front_catch_height > 0 && back_catch_height > 0);

function hook_top(z) =
    -hook_headroom - hook_curve_drop * pow(2 * z / clip_width - 1, 2);

// Front is to the left; y=0 is the underside of the apron.
module profile() {
    union() {
        // Bridge and flexible arms.
        translate([-half_apron - wall, -wall])
            square([2 * (half_apron + wall), wall]);
        translate([-half_apron - wall, -wall])
            square([wall, front_catch_bottom + front_catch_height + wall + 2]);
        translate([half_apron, -wall])
            square([wall, back_catch_bottom + back_catch_height + wall + 1]);

        translate([-half_apron, front_catch_bottom])
            square([catch_projection, front_catch_height]);
        translate([half_apron - catch_projection, back_catch_bottom])
            square([catch_projection, back_catch_height]);
    }
}

// The curved cross-section runs along z, parallel to the apron.
module curved_strip(x_start, x_end, top_offset) {
    translate([x_start, 0, 0])
        multmatrix([[0, 0, 1, 0],
                    [0, 1, 0, 0],
                    [1, 0, 0, 0],
                    [0, 0, 0, 1]])
            linear_extrude(height = x_end - x_start)
                polygon(concat(
                    [for (i = [0:40])
                        let(z = clip_width * i / 40)
                        [z, hook_top(z) + top_offset]],
                    [for (i = [40:-1:0])
                        let(z = clip_width * i / 40)
                        [z, hook_top(z) - hook_thickness]]
                ));
}

union() {
    linear_extrude(height = clip_width)
        profile();

    // The rear neck leaves the front open for inserting the headband.
    translate([neck_front, neck_bottom, 0])
        cube([wall, -wall - neck_bottom + 0.1, clip_width]);
    curved_strip(hook_front, hook_back, 0);
    curved_strip(hook_front - lip_thickness, hook_front + 0.1, lip_rise);
}