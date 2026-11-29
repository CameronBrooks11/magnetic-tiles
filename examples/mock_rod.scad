// Printed stand-ins for the magnet rods, to test the pause and the fit; prints standing up
include <../magnetic_tiles.scad>

mock_count = 4;
// Chamfer at the foot, to take up elephant's foot
mock_foot = 0.3;

for (i = [0:mock_count - 1])
    translate([i * (magnet_d + 3), 0, 0]) {
        cylinder(d1=magnet_d - 2 * mock_foot, d2=magnet_d, h=mock_foot);
        translate([0, 0, mock_foot]) cylinder(d=magnet_d, h=magnet_l - mock_foot);
    }
