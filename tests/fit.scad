// tile_errors accepts every example shape and refuses the broken ones
include <../magnetic_tiles.scad>

s = 76.2;
all3 = [0:2];
all4 = [0:3];

// every example shape builds
for (p = [regular_polygon(3, s), regular_polygon(4, s), regular_polygon(5, s), regular_polygon(6, s), [[0, 0], [s, 0], [0, s]], [[0, 0], [s, 0], [s * 1.5, s * sqrt(3) / 2], [s / 2, s * sqrt(3) / 2]]])
    assert(tile_errors(p, [0:len(p) - 1]) == [], str(p, tile_errors(p, [0:len(p) - 1])));

// two magnets per edge, symmetric about the midpoint
assert(magnet_offsets() == [-magnet_spacing / 2, magnet_spacing / 2]);
assert(len(bore_ends(regular_polygon(4, s), all4)) == 8);

// the bore sits wall from the edge face and from the top and bottom
assert(abs(inside_dist(regular_polygon(4, s), 0, bore_ends(regular_polygon(4, s), [0])[0][1]) - (wall + bore_r)) < 1e-5);
assert(thickness / 2 - bore_r >= wall);

// refused: clockwise points, a concave corner, an edge too short for two magnets
assert(tile_errors([[0, 0], [0, s], [s, 0]], all3) != []);
assert(tile_errors([[0, 0], [s, 0], [s / 2, s / 4], [s / 2, s]], all4) != []);
assert(tile_errors(regular_polygon(3, 40), all3) != []);
// refused: a sharp corner where the bores of neighbouring edges meet
assert(tile_errors([[0, 0], [s, 0], [s, 15]], all3) != []);
