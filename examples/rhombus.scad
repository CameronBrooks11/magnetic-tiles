// 60/120 rhombus, 76.2 mm sides: two equilateral triangles in one piece
include <../magnetic_tiles.scad>

s = 76.2;
magnetic_tile([[0, 0], [s, 0], [s * 1.5, s * sqrt(3) / 2], [s / 2, s * sqrt(3) / 2]]);
