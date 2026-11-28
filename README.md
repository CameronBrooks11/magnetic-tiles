# magnetic-tiles

Magnetic construction tiles of any convex polygon, in OpenSCAD. Each edge
holds diametrically magnetised rods sealed in a bore parallel to the edge. A
rod turns to meet whatever it touches, so any edge joins any other, face up or
face down, at any angle. With the magnet spacing set to match, the tiles also
join commercial 3-inch magnetic tiles.

![A pentagon tile](assets/pentagon.png)

## Use it

```openscad
include <magnetic_tiles.scad>

magnetic_tile(regular_polygon(5, 76.2));       // any regular polygon
magnetic_tile([[0, 0], [76.2, 0], [0, 76.2]]); // or any convex outline, counter-clockwise
magnetic_tile(points, edges = [0, 2]);         // magnets on some edges only
```

The magnets on every edge are centred on its midpoint at the same spacing, so
edges of different lengths still meet magnet to magnet when their midpoints
line up. A tile that cannot be built is refused with the reason: a bore too
close to a face, a corner or another bore, an edge too short, a corner that is
not convex.

## Parameters

| Parameter          | Default | Description                                                   |
| ------------------ | ------- | ------------------------------------------------------------- |
| `thickness`        | 6       | Tile thickness                                                |
| `chamfer`          | 1       | 45° chamfer top and bottom of each edge; the hinge            |
| `corner_r`         | 2       | Corner rounding                                               |
| `frame_w`          | 8       | Solid frame round the window                                  |
| `panel_t`          | 1.6     | Panel under the window; 0 leaves it open                      |
| `magnet_d`         | 3       | Rod diameter                                                  |
| `magnet_l`         | 10      | Rod length                                                    |
| `magnets_per_edge` | 2       | Magnets on each edge                                          |
| `magnet_spacing`   | 38.1    | Centre to centre on an edge                                   |
| `bore_gap`         | 0.25    | Radial gap round the rod, so it turns                         |
| `bore_end_gap`     | 0.5     | Gap at each end of the rod                                    |
| `wall`             | 1.2     | Least plastic round a bore                                    |

The defaults are nominal. To match commercial tiles, measure their thickness
and the distance between the two magnets on one edge, and set `thickness` and
`magnet_spacing`. Override from the command line:

```sh
openscad -D thickness=6.3 -D magnet_spacing=40 -o square.stl examples/square.scad
```

## Print it

Print flat in PETG. The console gives the height of the bore ceilings:

```
ECHO: "magnetic_tile: 10 magnets, Ø3 x 10 diametric; pause before the first layer above z = 4.75"
```

Add a pause before that layer in the slicer, drop a rod into each bore, and
resume. The rods must be diametrically magnetised: an axially magnetised rod
cannot turn its poles towards the edge.

Print `examples/coupon.scad` first: one edge with two magnets. Check that the
rods turn freely, then hold it against another tile to check the joint.

## Magnets and children

A loose magnet that is swallowed is a serious hazard. Sealing a magnet into a
print does not prove it stays sealed. Before a tile goes to a child, break
some on purpose: drop them onto concrete, stand on them, bend them until they
snap. Every magnet must still be enclosed, even in a broken tile.

## Develop

`just test` evaluates the tests and examples and checks that bad parameters
are refused. `just check` checks the formatting, `just stl` renders every
example to `out/`, and `just images` renders the picture above.

## License

[MIT](LICENSE)
