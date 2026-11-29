// Fit coupon: one 76.2 mm edge with its magnets, to tune the bore and check the hold against a commercial tile
include <../magnetic_tiles.scad>

magnetic_tile([[0, 0], [76.2, 0], [76.2, 16], [0, 16]], edges=[0]);
