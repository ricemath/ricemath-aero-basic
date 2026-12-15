Plan: port lifting_line, elliptic_wing, naca5_constants, naca5_camber to Ada (ada/src), following go/ and src/.
naca5_surface needs Naca4Thickness, which no Ada row has ported yet: left for the continuation row.
Tests: replay of the fixture rows in f64 and f32 in a new ada/tests unit, plus ports of the Rust tests.
Then run tools/gate.sh Ada steps.
- 2026-12-15T19:10:36Z launcher: no commit for 60 s; 243 s elapsed. Files changed so far: ada/src/ricemath_aero_basic-lifting_line.adb, ada/src/ricemath_aero_basic-lifting_line.ads, ada/src/ricemath_aero_basic-naca5.adb, ada/src/ricemath_aero_basic-naca5.ads, ada/tests/test_runner.adb, ada/tests/wing_tests.adb, ada/tests/wing_tests.ads, docs/worker-notes/demand-bdcfcf629bdc4ec6845d5c16c07fa685.md.
- 2026-12-15T19:11:38Z launcher: no commit for 60 s; 304 s elapsed. Files changed so far: ada/src/ricemath_aero_basic-lifting_line.adb, ada/src/ricemath_aero_basic-lifting_line.ads, ada/src/ricemath_aero_basic-naca5.adb, ada/src/ricemath_aero_basic-naca5.ads, ada/tests/test_runner.adb, ada/tests/wing_tests.adb, ada/tests/wing_tests.ads, docs/worker-notes/demand-bdcfcf629bdc4ec6845d5c16c07fa685.md.
