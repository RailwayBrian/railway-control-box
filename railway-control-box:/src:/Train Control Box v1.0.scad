// Parametric Railway Control Box with Removable Lid
// Designed for model railway control with switch/LED holes and D-sub connector

// ===== PARAMETERS =====
// Box dimensions
box_width = 169;          // Internal width
box_depth = 52;          // Internal depth  
box_height = 20;          // Internal height
wall_thickness = 2;       // Wall thickness

// Lid parameters
lid_lip_width = 3;        // Width of the lip that goes inside the box
lid_lip_depth = 5;        // How deep the lip goes into the box
lid_thickness = 3;        // Thickness of the lid top
enable_angled_lid = false; // Enable angled lid for better ergonomics
lid_angle = 15;           // Angle of the lid in degrees (0 = flat, 15-30 recommended)

// Component holes in lid
enable_3mm_holes = true;  // Enable 3mm LED holes
enable_5mm_holes = false;  // Enable 5mm switch/LED holes
enable_8mm_holes = true;  // Enable 8mm push button switch holes
num_3mm_rows = 1;         // Number of rows of 3mm holes
num_3mm_per_row = 11;      // Number of 3mm holes per row
num_5mm_rows = 1;         // Number of rows of 5mm holes  
num_5mm_per_row = 4;      // Number of 5mm holes per row
num_8mm_rows = 1;         // Number of rows of 8mm holes
num_8mm_per_row = 11;      // Number of 8mm holes per row
hole_spacing = 14;        // Spacing between hole centers
row_spacing = 10;         // Spacing between rows
holes_start_from_center = true;  // Center holes in box (true) or start from edge (false)

// D-sub connector (DB25)
enable_dsub = false;       // Enable D-sub connector hole
dsub_width = 39;          // DB25 connector width
dsub_height = 13;         // DB25 connector height
dsub_screw_spacing = 47.04; // Distance between mounting screws
dsub_screw_diameter = 3.2;  // Mounting screw holes

// Rendering options
render_box = false;        // Render the main box
render_lid = true;        // Render the lid
separate_parts = true;    // Separate lid from box for printing

// ===== CALCULATED VALUES =====
outer_width = box_width + 2 * wall_thickness;
outer_depth = box_depth + 2 * wall_thickness;
outer_height = box_height + wall_thickness;

// Calculate angled lid dimensions
lid_depth_adjustment = enable_angled_lid ? outer_depth * cos(lid_angle) : outer_depth;
lid_height_addition = enable_angled_lid ? outer_depth * sin(lid_angle) : 0;

// ===== MAIN BOX =====
module main_box() {
    difference() {
        // Outer box
        if (enable_angled_lid) {
            // Angled box - taller at back to accommodate angled lid
            back_height_addition = outer_depth * tan(lid_angle);
            hull() {
                // Front edge (normal height)
                translate([0, 0, 0])
                    cube([outer_width, 0.1, outer_height]);
                // Back edge (taller)
                translate([0, outer_depth - 0.1, 0])
                    cube([outer_width, 0.1, outer_height + back_height_addition]);
            }
        } else {
            // Standard rectangular box
            cube([outer_width, outer_depth, outer_height]);
        }
        
        // Inner cavity - also angled if lid is angled
        translate([wall_thickness, wall_thickness, wall_thickness]) {
            if (enable_angled_lid) {
                back_height_addition = (outer_depth - 2 * wall_thickness) * tan(lid_angle);
                hull() {
                    // Front edge cavity
                    cube([box_width, 0.1, box_height + 1]);
                    // Back edge cavity (taller)  
                    translate([0, box_depth - 0.1, 0])
                        cube([box_width, 0.1, box_height + back_height_addition + 1]);
                }
            } else {
                cube([box_width, box_depth, box_height + 1]);
            }
        }
        
        // D-sub connector cutout in back wall
        if (enable_dsub) {
            back_wall_height = enable_angled_lid ? 
                outer_height + outer_depth * tan(lid_angle) - wall_thickness :
                outer_height;
            
            translate([outer_width - wall_thickness - 1, 
                      (outer_depth - dsub_width) / 2, 
                      wall_thickness + 10])
                cube([wall_thickness + 2, dsub_width, dsub_height]);
            
            // Mounting screw holes
            translate([outer_width - wall_thickness/2, 
                      outer_depth/2 - dsub_screw_spacing/2, 
                      wall_thickness + 10 + dsub_height/2])
                rotate([0, 90, 0])
                    cylinder(h=wall_thickness + 2, d=dsub_screw_diameter, center=true);
                    
            translate([outer_width - wall_thickness/2, 
                      outer_depth/2 + dsub_screw_spacing/2, 
                      wall_thickness + 10 + dsub_height/2])
                rotate([0, 90, 0])
                    cylinder(h=wall_thickness + 2, d=dsub_screw_diameter, center=true);
        }
    }
}

// ===== LID WITH LIP =====
module lid_with_lip() {
    angled_lid_shape();
}

module angled_lid_shape() {
    difference() {
        union() {
            // Main lid top - angled to match box opening
            if (enable_angled_lid) {
                // Create angled lid surface
                back_height_addition = outer_depth * tan(lid_angle);
                hull() {
                    // Front edge
                    cube([outer_width, 0.1, lid_thickness]);
                    // Back edge (higher)
                    translate([0, outer_depth - 0.1, back_height_addition])
                        cube([outer_width, 0.1, lid_thickness]);
                }
                
                // Angled lip
                translate([wall_thickness + lid_lip_width, 
                          wall_thickness + lid_lip_width, 
                          0]) {
                    lip_back_height_addition = (box_depth - 2 * lid_lip_width) * tan(lid_angle);
                    hull() {
                        // Front edge lip
                        translate([0, 0, lid_thickness])
                            cube([box_width - 2 * lid_lip_width, 0.1, lid_lip_depth]);
                        // Back edge lip (higher)
                        translate([0, box_depth - 2 * lid_lip_width - 0.1, lid_thickness + lip_back_height_addition])
                            cube([box_width - 2 * lid_lip_width, 0.1, lid_lip_depth]);
                    }
                }
            } else {
                // Flat lid
                cube([outer_width, outer_depth, lid_thickness]);
                
                // Standard lip
                translate([wall_thickness + lid_lip_width, 
                          wall_thickness + lid_lip_width, 
                          lid_thickness])
                    cube([box_width - 2 * lid_lip_width, 
                          box_depth - 2 * lid_lip_width, 
                          lid_lip_depth]);
            }
        }
        
        // Now cut all holes through the entire lid assembly
        // Calculate total rows needed and current row counter
        total_rows = (enable_3mm_holes ? num_3mm_rows : 0) + 
                    (enable_5mm_holes ? num_5mm_rows : 0) + 
                    (enable_8mm_holes ? num_8mm_rows : 0);
        total_height_needed = (total_rows - 1) * row_spacing;
        base_start_y = holes_start_from_center ? 
            (outer_depth - total_height_needed) / 2 : 
            wall_thickness + hole_spacing;
        
        current_row = 0;  // This will be incremented as we place hole types
        
        // 3mm holes
        if (enable_3mm_holes) {
            // Calculate starting position - either centered or from edge
            total_width_3mm = (num_3mm_per_row - 1) * hole_spacing;
            start_x_3mm = holes_start_from_center ? 
                (outer_width - total_width_3mm) / 2 : 
                wall_thickness + hole_spacing;
            
            for (row = [0:num_3mm_rows-1]) {
                for (col = [0:num_3mm_per_row-1]) {
                    hole_y = base_start_y + (current_row + row) * row_spacing;
                    hole_z_offset = enable_angled_lid ? hole_y * tan(lid_angle) : 0;
                    translate([start_x_3mm + col * hole_spacing,
                              hole_y,
                              -1])
                        cylinder(h=lid_thickness + lid_lip_depth + hole_z_offset + 5, d=3.1, $fn=20);
                }
            }
            current_row = current_row + num_3mm_rows;
        }
        
        // 5mm holes  
        if (enable_5mm_holes) {
            // Calculate starting position - either centered or from edge
            total_width_5mm = (num_5mm_per_row - 1) * hole_spacing;
            start_x_5mm = holes_start_from_center ? 
                (outer_width - total_width_5mm) / 2 : 
                wall_thickness + hole_spacing;
            
            for (row = [0:num_5mm_rows-1]) {
                for (col = [0:num_5mm_per_row-1]) {
                    hole_y = base_start_y + (current_row + row) * row_spacing;
                    hole_z_offset = enable_angled_lid ? hole_y * tan(lid_angle) : 0;
                    translate([start_x_5mm + col * hole_spacing,
                              hole_y,
                              -1])
                        cylinder(h=lid_thickness + lid_lip_depth + hole_z_offset + 5, d=5, $fn=20);
                }
            }
            current_row = current_row + num_5mm_rows;
        }
        
        // 8mm holes for push button switches
        if (enable_8mm_holes) {
            // Calculate starting position - either centered or from edge
            total_width_8mm = (num_8mm_per_row - 1) * hole_spacing;
            start_x_8mm = holes_start_from_center ? 
                (outer_width - total_width_8mm) / 2 : 
                wall_thickness + hole_spacing;
            
            for (row = [0:num_8mm_rows-1]) {
                for (col = [0:num_8mm_per_row-1]) {
                    hole_y = base_start_y + (current_row + row) * row_spacing;
                    hole_z_offset = enable_angled_lid ? hole_y * tan(lid_angle) : 0;
                    translate([start_x_8mm + col * hole_spacing,
                              hole_y,
                              -1])
                        cylinder(h=lid_thickness + lid_lip_depth + hole_z_offset + 5, d=6.6, $fn=30);
                }
            }
        }
    }
}

// ===== ASSEMBLY =====
if (separate_parts) {
    // Render parts separately for 3D printing
    if (render_box) {
        main_box();
    }
    
    if (render_lid) {
        translate([outer_width + 10, 0, 0])
            lid_with_lip();
    }
} else {
    // Render assembled for visualization
    if (render_box) {
        main_box();
    }
    
    if (render_lid) {
        translate([0, 0, outer_height])
            lid_with_lip();
    }
}

// ===== PREVIEW HELP =====
echo("=== PARAMETRIC RAILWAY CONTROL BOX ===");
echo(str("Box outer dimensions: ", outer_width, "mm x ", outer_depth, "mm x ", outer_height, "mm"));
echo(str("Box inner dimensions: ", box_width, "mm x ", box_depth, "mm x ", box_height, "mm"));
echo(str("Total 3mm holes: ", num_3mm_rows * num_3mm_per_row));
echo(str("Total 5mm holes: ", num_5mm_rows * num_5mm_per_row));
echo(str("Total 8mm holes: ", num_8mm_rows * num_8mm_per_row));
echo("D-sub connector: ", enable_dsub ? "Enabled" : "Disabled");
echo("=== Adjust parameters at top of file ===");