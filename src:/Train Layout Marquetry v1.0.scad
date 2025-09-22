// Track Layout Schematic Lid - Marquetry Style
// Separate pieces printed in different colors for inlay effect

// ===== TRACK LAYOUT DEFINITION =====
// Grid-based layout using simple codes:
// "S"  = Straight section
// "LT" = Left hand turnout/point  
// "RT" = Right hand turnout/point
// "LC" = Left curve
// "RC" = Right curve
// "X"  = Crossover
// "DL" = Diagonal Left connector (for offset turnout connections)
// "DR" = Diagonal Right connector (for offset turnout connections)
// ""   = Empty space

track_layout = [
     ["",   "", "",  "DL","S"],      // Row 1 - Right turnout in column 1
    ["S", "S", "X",  "S","S"],    // Row 2 - Left turnout in column 0, Diagonal Right connector
    ["S",  "LT",  "LT",  "S","S"],     // Row 3
    ["S",   "DR",   "",  "",""]       // Row 4
];

// Each piece can be rotated: 0, 90, 180, 270 degrees
track_rotations = [
   [0,   0,   0,   0,0],         // Row 1 rotations
    [0,   0,   0,   0,0],         // Row 2 rotations
    [0,   0,   180,   0,0],         // Row 3 rotations
    [0,   0,   0,   0,0]          // Row 4 rotations
];

// ===== PARAMETERS =====
// Grid and sizing
grid_size = 15;              // Size of each grid cell (mm)
track_width = 2;             // Width of track lines (mm)
piece_gap = 1;               // Gap between pieces (mm)
inlay_depth = 0.6;           // Depth of inlay recesses (mm)

// LED integration
enable_led_holes = true;      // Enable LED holes in track pieces
led_hole_diameter = 3.2;      // 3mm LED + clearance
led_hole_depth = 2;           // Depth for LED to sit in piece

// Lid construction
lid_thickness = 3;           // Base lid thickness (mm)
lid_border = 10;             // Border around track area (mm)
lid_lip_width = 3;           // Lip width for box fit
lid_lip_depth = 5;           // Lip depth

// Box dimensions (calculated from track layout)
layout_rows = len(track_layout);
layout_cols = len(track_layout[0]);
track_area_width = layout_cols * grid_size + (layout_cols - 1) * piece_gap;
track_area_height = layout_rows * grid_size + (layout_rows - 1) * piece_gap;
lid_width = track_area_width + 2 * lid_border;
lid_height = track_area_height + 2 * lid_border;

// Rendering options
render_lid_with_inlays = true;    // Show complete lid with inlay recesses
render_track_pieces = true;       // Show separate track pieces for printing
separate_for_printing = true;     // Separate pieces for multi-color printing

echo("=== TRACK LAYOUT LID ===");
echo(str("Layout size: ", layout_cols, " x ", layout_rows, " pieces"));
echo(str("Track area: ", track_area_width, "mm x ", track_area_height, "mm"));
echo(str("Lid dimensions: ", lid_width, "mm x ", lid_height, "mm"));

// ===== TRACK PIECE SHAPES =====
module track_straight() {
    // Simple straight track section with LED hole
    difference() {
        translate([-grid_size/2, -track_width/2, 0])
            cube([grid_size, track_width, inlay_depth + 1]);
        
        // LED hole in center (aligned to 2.54mm grid)
        if (enable_led_holes) {
            translate([0, 0, -0.5])
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
        }
    }
}

module track_left_turnout() {
    // Left hand turnout/point - with extended branch tail and LED holes
    difference() {
        union() {
            // Main line (straight) - full width
            translate([-grid_size/2, -track_width/2, 0])
                cube([grid_size, track_width, inlay_depth + 1]);
            // Branch line (angled left) - extended beyond grid boundary
            translate([-grid_size/2+3, -track_width/2, 0]) {
                rotate([0, 0, 32])  // 32 degrees
                    cube([grid_size * 1.0, track_width, inlay_depth + 1]);
            }
        }
        
        // LED holes for route indication - positioned as shown in red dots
        if (enable_led_holes) {
            // Main line LED (on the straight track)
            translate([2.54, 0, -0.5])  // Forward along the straight track
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
            
            // Branch line LED (on the branch track)
            translate([2.54, 5.08, -0.5])  // Out along the left branch - grid aligned
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
        }
    }
}

module track_right_turnout() {
    // Right hand turnout/point - with extended branch tail and LED holes
    difference() {
        union() {
            // Main line (straight) - full width
            translate([-grid_size/2, -track_width/2, 0])
                cube([grid_size, track_width, inlay_depth + 1]);
            // Branch line (angled right) - extended beyond grid boundary
            translate([-grid_size/2+2, track_width/2-1.685, 0]) {
                rotate([0, 0, -32.2])  // -32.2 degrees
                    cube([grid_size * 1.0, track_width, inlay_depth + 1]);
            }
        }
        
        // LED holes for route indication - positioned as shown in red dots
        if (enable_led_holes) {
            // Main line LED (on the straight track)
            translate([2.54, 0, -0.5])  // Forward along the straight track
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
            
            // Branch line LED (on the branch track)
            translate([2.54, -5.08, -0.5])  // Out along the right branch - grid aligned
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
        }
    }
}

module track_left_curve() {
    // Left curve - quarter circle
    difference() {
        translate([-grid_size/2, -grid_size/2, 0])
            cylinder(h=inlay_depth + 1, r=grid_size, $fn=32);
        translate([-grid_size/2, -grid_size/2, -0.5])
            cylinder(h=inlay_depth + 2, r=grid_size - track_width, $fn=32);
        // Cut to show only the curve we want
        translate([-grid_size, -grid_size, -0.5])
            cube([grid_size, grid_size, inlay_depth + 2]);
    }
}

module track_right_curve() {
    // Right curve - quarter circle
    difference() {
        translate([grid_size/2, -grid_size/2, 0])
            cylinder(h=inlay_depth + 1, r=grid_size, $fn=32);
        translate([grid_size/2, -grid_size/2, -0.5])
            cylinder(h=inlay_depth + 2, r=grid_size - track_width, $fn=32);
        // Cut to show only the curve we want
        translate([0, -grid_size, -0.5])
            cube([grid_size, grid_size, inlay_depth + 2]);
    }
}

module track_crossover() {
    // Simple crossover - two intersecting straight tracks with LED holes
    difference() {
        union() {
            // Horizontal track
            translate([-grid_size/2, -track_width/2, 0])
                cube([grid_size, track_width, inlay_depth + 1]);
          
            // Vertical track top
            translate([-track_width/2-6, -grid_size/2+8, 0])
           rotate([0, 0, -60])  // Changed to -57 degrees    
            cube([track_width, grid_size+1, inlay_depth + 1]);
           
            // Vertical track bottom
           rotate([0, 0, -60])  // Changed to -57 degrees
            translate([-track_width/2+3, -grid_size/2-3, 0])
               
            cube([track_width, grid_size+1, inlay_depth + 1]);
        }
        
        // LED holes for crossover route indication
        if (enable_led_holes) {
            // Horizontal route LED (center)
            translate([0, 0, -0.5])
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
            
            // Diagonal route LED (top right)
            translate([2.54, 5.08, -0.5])
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
                
            // Third LED (bottom left)
            translate([-2.54, -5.08, -0.5])
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
        }
    }
}

module track_diagonal_left() {
    // Diagonal Left connector - straight angled sections with LED hole
    difference() {
        union() {
            translate([-grid_size/2+0.6, -track_width/2-7.55, 0])
                rotate([0, 0, 31.5])  // 31.5 degrees      
                    cube([grid_size, track_width, inlay_depth + 1]);
            translate([-grid_size/2+10, -track_width/2, 0])
                cube([grid_size-10, track_width, inlay_depth + 1]);
        }
        
        // LED hole for diagonal connector
        if (enable_led_holes) {
            translate([-2.54, -5.08, -0.5])  // DL specific position
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
        }
    }
}

module track_diagonal_right() {
    // Diagonal Right connector - straight angled sections with LED hole
    difference() {
        union() {
            translate([-grid_size/2+2.7, -track_width/2, 0])
                rotate([0, 0, 31.5])  // 31.5 degrees      
                    cube([grid_size, track_width, inlay_depth + 1]);
            translate([-grid_size/2, -track_width/2, 0])
                cube([grid_size-10, track_width, inlay_depth + 1]);
        }
        
        // LED hole for diagonal connector
        if (enable_led_holes) {
            translate([2.54, 5.08, -0.5])  // DR specific position
                cylinder(h=led_hole_depth + 1, d=led_hole_diameter, $fn=16);
        }
    }
}

// ===== TRACK PIECE SELECTOR =====
module track_piece(type, rotation = 0) {
    rotate([0, 0, rotation]) {
        if (type == "S") {
            track_straight();
        } else if (type == "LT") {
            track_left_turnout();
        } else if (type == "RT") {
            track_right_turnout();
        } else if (type == "LC") {
            track_left_curve();
        } else if (type == "RC") {
            track_right_curve();
        } else if (type == "X") {
            track_crossover();
        } else if (type == "DL") {
            track_diagonal_left();
        } else if (type == "DR") {
            track_diagonal_right();
        }
        // Empty string or unknown type = no piece
    }
}

// ===== LID WITH INLAY RECESSES =====
module lid_with_inlays() {
    difference() {
        // Base lid
        cube([lid_width, lid_height, lid_thickness]);
        
        // Create inlay recesses for each track piece
        for (row = [0:layout_rows-1]) {
            for (col = [0:layout_cols-1]) {
                piece_type = track_layout[row][col];
                if (piece_type != "") {
                    piece_rotation = track_rotations[row][col];
                    
                    // Calculate position
                    pos_x = lid_border + col * (grid_size + piece_gap) + grid_size/2;
                    pos_y = lid_border + (layout_rows - 1 - row) * (grid_size + piece_gap) + grid_size/2;
                    
                    translate([pos_x, pos_y, lid_thickness - inlay_depth])
                        track_piece(piece_type, piece_rotation);
                }
            }
        }
        
        // Create LED holes through the lid (for LEDs mounted on Veroboard underneath)
        if (enable_led_holes) {
            for (row = [0:layout_rows-1]) {
                for (col = [0:layout_cols-1]) {
                    piece_type = track_layout[row][col];
                    if (piece_type != "") {
                        piece_rotation = track_rotations[row][col];
                        
                        // Calculate position
                        pos_x = lid_border + col * (grid_size + piece_gap) + grid_size/2;
                        pos_y = lid_border + (layout_rows - 1 - row) * (grid_size + piece_gap) + grid_size/2;
                        
                        // Add LED holes based on piece type
                        translate([pos_x, pos_y, -0.5]) {
                            rotate([0, 0, piece_rotation]) {
                                if (piece_type == "S") {
                                    // Single LED hole for straight section
                                    cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                } else if (piece_type == "LT" || piece_type == "RT") {
                                    // Two LED holes for turnouts - grid aligned positions
                                    // Main line LED (forward along straight track)
                                    translate([2.54, 0, 0])
                                        cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    // Branch LED (out along branch)
                                    if (piece_type == "LT") {
                                        translate([2.54, 5.08, 0])  // Grid aligned: 2 × 2.54mm
                                            cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    } else {
                                        translate([2.54, -5.08, 0])  // Grid aligned: -2 × 2.54mm
                                            cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    }
                                } else if (piece_type == "X") {
                                    // Three LED holes for crossover - triangular pattern
                                    // Horizontal route LED (center)
                                    translate([0, 0, 0])
                                        cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    // Diagonal route LED (top right)
                                    translate([2.54, 5.08, 0])
                                        cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    // Third route LED (bottom left)
                                    translate([-2.54, -5.08, 0])
                                        cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                } else if (piece_type == "DL" || piece_type == "DR") {
                                    // Separate LED holes for diagonal connectors
                                    if (piece_type == "DL") {
                                        translate([-2.54, -5.08, 0])  // DL specific position
                                            cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    } else {
                                        translate([2.54, 5.08, 0])  // DR specific position
                                            cylinder(h=lid_thickness + 1, d=led_hole_diameter, $fn=16);
                                    }
                                }
                                // Add more piece types as needed (X, DL, DR, etc.)
                            }
                        }
                    }
                }
            }
        }
    }
}

// ===== SEPARATE TRACK PIECES FOR PRINTING =====
module separate_track_pieces() {
    spacing = 25;  // Clear spacing between pieces
    
    echo("=== GENERATING TRACK PIECES ===");
    
    // Generate pieces explicitly to avoid loop variable issues
    pieces = [for (row = [0:layout_rows-1]) 
              for (col = [0:layout_cols-1]) 
              if (track_layout[row][col] != "") 
              [track_layout[row][col], track_rotations[row][col]]];
    
    echo(str("Found ", len(pieces), " pieces to generate"));
    
    for (i = [0:len(pieces)-1]) {
        piece_type = pieces[i][0];
        piece_rotation = pieces[i][1];
        
        print_col = i % 4;  // 4 pieces per row
        print_row = floor(i / 4);
        
        echo(str("Piece ", i, ": ", piece_type, " at (", print_col, ",", print_row, ")"));
        
        translate([print_col * spacing, print_row * spacing, 0]) {
            // Create the actual track piece for printing
            track_piece(piece_type, piece_rotation);
        }
    }
}

// ===== ASSEMBLY =====
if (separate_for_printing) {
    // Render parts separately for multi-color printing
    if (render_lid_with_inlays) {
        lid_with_inlays();
    }
    
    if (render_track_pieces) {
        translate([lid_width + 20, 0, 0])
            separate_track_pieces();
    }
} else {
    // Render assembled for visualization
    if (render_lid_with_inlays) {
        lid_with_inlays();
    }
    
    if (render_track_pieces) {
        // Show pieces in their inlay positions
        for (row = [0:layout_rows-1]) {
            for (col = [0:layout_cols-1]) {
                piece_type = track_layout[row][col];
                if (piece_type != "") {
                    piece_rotation = track_rotations[row][col];
                    
                    pos_x = lid_border + col * (grid_size + piece_gap) + grid_size/2;
                    pos_y = lid_border + (layout_rows - 1 - row) * (grid_size + piece_gap) + grid_size/2;
                    
                    translate([pos_x, pos_y, lid_thickness - inlay_depth])
                        track_piece(piece_type, piece_rotation);
                }
            }
        }
    }
}