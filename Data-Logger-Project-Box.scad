// Data Logger Project Box v1.4.1 | 2026-12-09
// Customizer dimensions in inches; output geometry in millimeters.
/* [Box dimensions] */
// Outside X (in)
outside_x = 3.50; // 0.01
// Outside Y (in)
outside_y = 5.00; // 0.01
// Total outside Z including cover, excluding screw heads (in)
outside_z = 2.00; // 0.01
// Wall, floor and cover thickness (in)
wall_thickness = 0.10; // 0.01
// Outside edge radius (in); 0 restores square edges
edge_radius = 0.05; // 0.01

/* [Cover locating lip] */
// Depth that the cover lip projects into the box (in); 0 disables the lip
lid_recess = 0.05; // 0.01
// Clearance between lip and inside wall / corner boss, per side (in)
lip_clearance = 0.010; // 0.001

/* [Board mounting posts] */
// Enable all four board mounting posts
board_posts_enabled = true;
// Height above inside floor (in)
post_height = 0.40; // 0.01
// X hole center-to-center spacing (in)
x_spacing = 2.20; // 0.01
// Y hole center-to-center spacing (in)
y_spacing = 3.20; // 0.01
// Automatically center the board post pattern along X
center_x = true;
// Automatically center the board post pattern along Y
center_y = true;
// Manual first hole center from outside left edge (in); used if center_x is off
x_offset = 0.65; // 0.01
// Manual first hole center from outside bottom edge (in); used if center_y is off
y_offset = 0.90; // 0.01

/* [Prototype PCB preview] */
// Show reference PCB in F5 preview only (never in F6 or STL)
show_prototype_board = true;
// Reference PCB thickness (in); assumed until measured
prototype_thickness = 0.063; // 0.001

/* [Screw fit] */
// Pilot diameter for #6 self-tapping screws (in); tune for filament and screw
pilot_diameter = 0.120; // 0.001
// Cover through-hole diameter (in)
cover_clearance = 0.150; // 0.001

/* [Output] */
// Select a part for STL export; Both is a laid-out preview
part = "Both"; // [Both,Box,Cover,Assembled]

/* [Hidden] */
$fn = 64;
inch = 25.4;
function mm(v) = v * inch;
function hundredth(v) = round(v*100)/100;
X = mm(hundredth(outside_x));
Y = mm(hundredth(outside_y));
Z = mm(hundredth(outside_z));
t = mm(hundredth(wall_thickness));
H = Z-t;
R = mm(hundredth(edge_radius));
recess = mm(hundredth(lid_recess));
fit_gap = mm(lip_clearance);
lip_width = min(t,mm(0.08));
lip_inset = t+fit_gap;
lip_inner = lip_inset+lip_width;
r = mm(0.350)/2;
pilot = mm(pilot_diameter);
clearance = mm(cover_clearance);
h = mm(hundredth(post_height));
dx = mm(hundredth(x_spacing));
dy = mm(hundredth(y_spacing));
// Center from actual box and hole spacing; preserve exact symmetry even at half-cent increments.
ox = center_x ? (X-dx)/2 : mm(hundredth(x_offset));
oy = center_y ? (Y-dy)/2 : mm(hundredth(y_offset));
eps = 0.02;
// Embed each cover boss into both adjacent walls without exterior protrusion.
c = max(r + mm(0.01), t + mm(0.10));
cover_centers = [for (x=[c,X-c], y=[c,Y-c]) [x,y]];
board_centers = [for (x=[ox,ox+dx], y=[oy,oy+dy]) [x,y]];

// Fixed physical PCB hole pattern; centered about the four holes.
pcb_x = mm(2.625);
pcb_y = mm(3.645);
pcb_dx = mm(2.20);
pcb_dy = mm(3.20);
pcb_x0 = ox - (pcb_x-pcb_dx)/2;
pcb_y0 = oy - (pcb_y-pcb_dy)/2;
pcb_centers = [for (x=[ox,ox+pcb_dx], y=[oy,oy+pcb_dy]) [x,y]];
pcb_t = mm(prototype_thickness);
function rect_distance(p) = norm([max(pcb_x0-p[0],0,p[0]-pcb_x0-pcb_x),
                                  max(pcb_y0-p[1],0,p[1]-pcb_y0-pcb_y)]);

assert(edge_radius >= 0 && R <= t, "Outside edge radius must be between zero and wall thickness.");
assert(t >= mm(0.03), "Wall thickness must be at least 0.03 inch.");
assert(X > 2*(c+r) && Y > 2*(c+r), "Box too small for corner bosses.");
assert(H-t > mm(0.10), "Box height too small for floor and cover.");
assert(c-t < r, "Corner boss must overlap wall.");
assert(pilot > 0 && pilot < mm(0.138), "Pilot must be smaller than #6 nominal major diameter.");
assert(clearance > mm(0.138) && clearance/2 < r, "Invalid cover clearance.");
assert(c-t > pilot/2, "Cover pilot must clear inside wall.");
assert(lid_recess >= 0 && recess <= H-t, "Lid recess must fit inside the cavity.");
if (recess > 0) {
    assert(fit_gap > 0, "Lip clearance must be positive.");
    assert(X > 2*lip_inner && Y > 2*lip_inner, "Box too small for locating lip.");
}
if (board_posts_enabled) {
    echo("Effective board offsets (in):", [ox/inch,oy/inch]);
    assert(h >= mm(0.10) && h < H-t, "Board post height must fit inside box.");
    assert(dx > 2*r && dy > 2*r, "Board posts overlap.");
    for (p=board_centers) {
        assert(p[0]-r >= t && p[0]+r <= X-t && p[1]-r >= t && p[1]+r <= Y-t,
               "Board post outside usable floor.");
        for (q=cover_centers)
            assert(norm(p-q) > 2*r, "Board post overlaps cover post.");
        if (recess > 0 && t+h > H-recess)
            assert(p[0]-r >= lip_inner && p[0]+r <= X-lip_inner &&
                   p[1]-r >= lip_inner && p[1]+r <= Y-lip_inner,
                   "Tall board post enters lid lip clearance zone.");
    }
}

module boss(p, height) {
    translate([p[0],p[1],t-eps]) cylinder(r=r,h=height+eps);
}

module pilot_hole(p, top, depth) {
    translate([p[0],p[1],top-depth]) cylinder(d=pilot,h=depth+eps);
}

// Round the four vertical corners and the exterior face perimeter at Z=0.
// The opposite face (mating surface) stays planar with a matching XY outline.
// Convex hull of corner spheres and top discs gives a spherical corner blend.
module rounded_exterior(height) {
    if (R == 0) cube([X,Y,height]);
    else intersection() {
        cube([X,Y,height]);
        hull() {
            for (x=[R,X-R], y=[R,Y-R]) {
                translate([x,y,R]) sphere(r=R);
                translate([x,y,max(R,height-eps)]) cylinder(r=R,h=eps);
            }
            // Exact flat bed contact, including when tessellated spheres lack a pole.
            translate([R,R,0]) cube([X-2*R,Y-2*R,eps]);
        }
    }
}

module box_body() {
    difference() {
        union() {
            difference() {
                rounded_exterior(H);
                translate([t,t,t]) cube([X-2*t,Y-2*t,H-t+eps]);
            }
            for (p=cover_centers) boss(p,H-t);
            if (board_posts_enabled)
                for (p=board_centers) boss(p,h);
        }
        // Blind holes; never pierce the enclosure floor.
        for (p=cover_centers) pilot_hole(p,H,min(mm(0.50),H-t));
        if (board_posts_enabled)
            for (p=board_centers) pilot_hole(p,t+h,h);
    }
}

// Cover prints exterior-face down, lip upward. Corner reliefs are cut from
// the lip only; the flat plate retains its four screw clearance holes.
module locating_lip() {
    if (recess > 0)
        difference() {
            translate([lip_inset,lip_inset,t-eps])
                cube([X-2*lip_inset,Y-2*lip_inset,recess+eps]);
            translate([lip_inner,lip_inner,t-2*eps])
                cube([X-2*lip_inner,Y-2*lip_inner,recess+3*eps]);
            for (p=cover_centers)
                translate([p[0],p[1],t-2*eps])
                    cylinder(r=r+fit_gap,h=recess+3*eps);
        }
}

module cover() {
    difference() {
        union() {
            rounded_exterior(t);
            locating_lip();
        }
        for (p=cover_centers)
            translate([p[0],p[1],-eps]) cylinder(d=clearance,h=t+recess+2*eps);
    }
}

// Reflect the printable orientation so the lip projects into the enclosure.
module installed_cover() {
    translate([0,0,Z]) mirror([0,0,1]) cover();
}

module prototype_pcb() {
    // Only called during F5 preview; physical board is never exported.
    color([0.08,0.55,0.25,0.68]) difference() {
        translate([pcb_x0,pcb_y0,t+h]) cube([pcb_x,pcb_y,pcb_t]);
        for (p=pcb_centers)
            translate([p[0],p[1],t+h-eps]) cylinder(d=clearance,h=pcb_t+2*eps);
    }
    if (abs(dx-pcb_dx)>eps || abs(dy-pcb_dy)>eps)
        echo("PCB WARNING: fixed prototype hole spacing differs from board post spacing.");
    if (pcb_x0<t || pcb_y0<t || pcb_x0+pcb_x>X-t || pcb_y0+pcb_y>Y-t)
        echo("PCB WARNING: prototype PCB intersects or exceeds enclosure walls.");
    if (t+h+pcb_t>H)
        echo("PCB WARNING: prototype PCB exceeds cover seating plane.");
    if (recess > 0 && t+h+pcb_t>H-recess &&
        (pcb_x0<lip_inner || pcb_y0<lip_inner ||
         pcb_x0+pcb_x>X-lip_inner || pcb_y0+pcb_y>Y-lip_inner))
        echo("PCB WARNING: prototype PCB enters lid lip clearance zone.");
    for (q=cover_centers)
        if (rect_distance(q)<r)
            echo("PCB WARNING: prototype PCB intersects cover boss at inches", q/inch,
                 "radial overlap inches",(r-rect_distance(q))/inch);
}

if (part == "Box" || part == "Both" || part == "Assembled") box_body();
if ($preview && show_prototype_board && board_posts_enabled && part != "Cover") {
    assert(pcb_t > 0, "Prototype PCB thickness must be positive.");
    prototype_pcb();
}
if (part == "Cover") cover();
if (part == "Both") translate([X+mm(0.25),0,0]) cover();
if (part == "Assembled") color("lightgray",0.65) installed_cover();
