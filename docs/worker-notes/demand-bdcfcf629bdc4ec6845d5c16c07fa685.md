Plan: port lifting_line, elliptic_wing, naca5_constants, naca5_camber to Ada (ada/src), following go/ and src/.
naca5_surface needs Naca4Thickness, which no Ada row has ported yet: left for the continuation row.
Tests: replay of the fixture rows in f64 and f32 in a new ada/tests unit, plus ports of the Rust tests.
Then run tools/gate.sh Ada steps.
