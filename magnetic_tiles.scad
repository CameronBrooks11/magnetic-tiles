// Magnetic construction tiles with sealed, free-turning magnets.
//
// magnetic_tile(points) turns any convex polygon into a tile. Each edge holds
// diametrically magnetised rods in a closed bore parallel to it, so a rod
// turns to meet whatever it touches. The print is paused at the bore ceiling
// to drop the rods in. Include this file, then call magnetic_tile().

/* [Tile] */
// Tile thickness
thickness = 6;
// Chamfer on the top and bottom of each edge; the hinge for 3D builds
chamfer = 1;
// Corner rounding radius
corner_r = 2;
// Width of the solid frame round the window
frame_w = 8;
// Panel thickness under the window; 0 leaves the window open
panel_t = 1.6;

/* [Magnets] */
// Rod diameter
magnet_d = 3;
// Rod length
magnet_l = 10;
// Magnets per edge, centred on the edge's midpoint
magnets_per_edge = 2;
// Distance between magnet centres on an edge
magnet_spacing = 38.1;
// Radial gap round the rod, so it turns
bore_gap = 0.25;
// Gap at each end of the rod
bore_end_gap = 0.5;
// Least plastic between a bore and any outside face or other bore
wall = 1.2;

/* [Hidden] */
$fn = 48;
eps = 0.01;

bore_r = magnet_d / 2 + bore_gap;
bore_l = magnet_l + 2 * bore_end_gap;
// Bore axis, in from the edge face and up from the bed
bore_in = wall + bore_r;
bore_z = thickness / 2;
// Flat bore ceiling: the layer to pause before
bore_ceiling = bore_z + bore_r;

// Regular polygon with the given side length, counter-clockwise
function regular_polygon(n, side) =
    let (r = side / (2 * sin(180 / n))) [for (i = [0:n - 1]) r * [cos(360 * i / n), sin(360 * i / n)]];

function unit(v) = v / norm(v);
function cross2(a, b) = a.x * b.y - a.y * b.x;
function edge_from(points, i) = points[i];
function edge_to(points, i) = points[ (i + 1) % len(points)];
function edge_dir(points, i) = unit(edge_to(points, i) - edge_from(points, i));
// Distance from p to the line of edge i, positive inside a counter-clockwise polygon
function inside_dist(points, i, p) = cross2(edge_dir(points, i), p - edge_from(points, i));

// Magnet centres along an edge, measured from its midpoint
function magnet_offsets() = [for (k = [0:magnets_per_edge - 1]) (k - (magnets_per_edge - 1) / 2) * magnet_spacing];

// Both ends of every bore axis on the given edges
function bore_ends(points, edges) =
    [
        for (i = edges) let (u = edge_dir(points, i), n = [-u.y, u.x], mid = (edge_from(points, i) + edge_to(points, i)) / 2) for (o = magnet_offsets()) let (c = mid + u * o + n * bore_in) [i, c - u * bore_l / 2, c + u * bore_l / 2],
    ];

function seg_point_dist(p, a, b) = let (d = b - a, t = max(0, min(1, (p - a) * d / (d * d)))) norm(p - (a + t * d));
function segs_cross(a, b, c, d) = sign(cross2(b - a, c - a)) != sign(cross2(b - a, d - a)) && sign(cross2(d - c, a - c)) != sign(cross2(d - c, b - c));
function seg_dist(a, b, c, d) = segs_cross(a, b, c, d) ? 0 : min(seg_point_dist(a, c, d), seg_point_dist(b, c, d), seg_point_dist(c, a, b), seg_point_dist(d, a, b));

// Every reason the tile cannot be built; empty when it can
function tile_errors(points, edges) =
    let (
        n = len(points),
        bores = bore_ends(points, edges)
    ) concat(
        [for (i = [0:n - 1]) if (cross2(edge_dir(points, i), edge_dir(points, (i + 1) % n)) <= 0) str("corner ", (i + 1) % n, " is not convex, or the points are not counter-clockwise")],
        thickness / 2 - bore_r < wall ? [str("thickness ", thickness, " leaves less than ", wall, " over and under the bore")] : [],
        (bore_in + bore_z - chamfer) / sqrt(2) < bore_r + wall ? ["chamfer cuts into the bore wall"] : [],
        frame_w < bore_in + bore_r + wall ? [str("frame_w must be at least ", bore_in + bore_r + wall, " to hold the bores")] : [],
        [
            for (b = bores) for (j = [0:n - 1]) if (j != b[0]) if (min(inside_dist(points, j, b[1]), inside_dist(points, j, b[2])) < bore_in) str("a bore on edge ", b[0], " runs into edge ", j, "; shorten magnet_spacing or the rod"),
        ],
        [
            for (k = [0:len(bores) - 1]) for (l = [k + 1:1:len(bores) - 1]) if (seg_dist(bores[k][1], bores[k][2], bores[l][1], bores[l][2]) < 2 * bore_r + wall) str("bores on edges ", bores[k][0], " and ", bores[l][0], " are closer than ", wall),
        ],
        [for (i = edges) if (norm(edge_to(points, i) - edge_from(points, i)) < (magnets_per_edge - 1) * magnet_spacing + bore_l + 2 * corner_r) str("edge ", i, " is too short for its magnets")]
    );

// Bore cross-section in the edge's frame: round, with a flat 45-degree top
// that prints as a short bridge
module bore_section() {
    w = bore_r * (sqrt(2) - 1);
    hull() {
        circle(r=bore_r);
        translate([-w, bore_r - eps]) square([2 * w, eps]);
    }
}

module tile_outline(points) {
    offset(r=corner_r) offset(delta=-corner_r) polygon(points);
}

// points: a convex polygon, counter-clockwise. edges: which edges get magnets.
module magnetic_tile(points, edges = undef) {
    me = is_undef(edges) ? [0:len(points) - 1] : edges;
    errors = tile_errors(points, me);
    assert(len(errors) == 0, str(errors));
    echo(str("magnetic_tile: ", len(bore_ends(points, me)), " magnets, Ø", magnet_d, " x ", magnet_l, " diametric; pause before the first layer above z = ", bore_ceiling));
    difference() {
        hull() {
            translate([0, 0, chamfer]) linear_extrude(thickness - 2 * chamfer) tile_outline(points);
            linear_extrude(thickness) offset(delta=-chamfer) tile_outline(points);
        }
        if (panel_t < thickness)
            translate([0, 0, panel_t > 0 ? panel_t : -1])
                linear_extrude(thickness + 2) offset(delta=-frame_w) tile_outline(points);
        for (b = bore_ends(points, me)) {
            a = b[1];
            d = b[2] - b[1];
            translate([a.x, a.y, bore_z]) rotate([0, 0, atan2(d.y, d.x)]) rotate([90, 0, 90])
                        linear_extrude(bore_l) bore_section();
        }
    }
}
