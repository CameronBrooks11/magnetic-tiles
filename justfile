default:
    @just --list

# Run tests/, evaluate every example, and check bad parameters are refused
test:
    #!/usr/bin/env bash
    set -uo pipefail
    failed=0
    # OpenSCAD exits 0 on a failed assert when exporting, so the output is read too.
    run() { out=$(openscad --hardwarnings --export-format echo -o - "$@" 2>&1) && ! grep -qE '^(WARNING|ERROR)' <<<"$out"; }
    for f in tests/*.scad examples/*.scad; do
        if run "$f"; then
            echo "ok     $f"
        else
            echo "FAIL   $f"
            grep -E '^(WARNING|ERROR|TRACE)' <<<"$out" | sed 's/^/       /'
            failed=1
        fi
    done
    # Each of these must be refused by tile_errors.
    while read -r def file; do
        if run -D "$def" "$file"; then
            echo "FAIL   $def $file was accepted"
            failed=1
        else
            echo "refuse $def $file"
        fi
    done <<'EOF'
    thickness=5 examples/square.scad
    chamfer=3 examples/square.scad
    frame_w=5 examples/square.scad
    magnet_spacing=60 examples/triangle.scad
    magnet_l=30 examples/hexagon.scad
    EOF
    exit $failed

# Everything CI runs, bar the tests
check: fmt-check

# Format the .scad sources with topiary (.topiary/languages.ncl)
fmt:
    git ls-files -z -co --exclude-standard '*.scad' | xargs -0 -r topiary format

# Check the .scad sources are formatted, without changing them
fmt-check:
    git ls-files -z -co --exclude-standard '*.scad' | xargs -0 -r -n1 topiary format --check

# Render every example to out/*.stl
stl:
    mkdir -p out
    for f in examples/*.scad; do openscad --hardwarnings -o "out/$(basename "$f" .scad).stl" "$f"; done

# Render the README picture
images:
    mkdir -p assets
    openscad examples/pentagon.scad -o assets/pentagon.png --imgsize=1200,900 --camera=0,0,0,55,0,25,300 --autocenter --viewall --colorscheme=Tomorrow
