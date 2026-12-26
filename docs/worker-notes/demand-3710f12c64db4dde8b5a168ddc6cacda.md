Plan: port naca6_thickness (4 fns) to Go first, then Ada, wasm, excel; commit after each.
Go port + test done and passing; docs next, then Ada.
Go committed incl docs. Ada next.
Ada package+tests written; building/running (tools/gate.sh ada steps manual).
- 2026-12-26T02:19:24Z launcher: no commit for 60 s; 305 s elapsed. Files changed so far: ada/src/ricemath_aero_basic-naca6.adb, ada/src/ricemath_aero_basic-naca6.ads, ada/src/ricemath_aero_basic-naca6_coeffs.ads, ada/src/ricemath_aero_basic-naca6_thickness.adb, ada/src/ricemath_aero_basic-naca6_thickness.ads, ada/tests/naca6_thickness_tests.adb, ada/tests/naca6_thickness_tests.ads, ada/tests/test_runner.adb, docs/go.md, docs/worker-notes/demand-3710f12c64db4dde8b5a168ddc6cacda.md, go/README.md, go/docs_naca6_test.go.
- 2026-12-26T02:21:26Z launcher: no commit for 60 s; 427 s elapsed. Files changed so far: ada/src/ricemath_aero_basic-naca6.adb, ada/src/ricemath_aero_basic-naca6.ads, ada/src/ricemath_aero_basic-naca6_coeffs.ads, ada/src/ricemath_aero_basic-naca6_thickness.adb, ada/src/ricemath_aero_basic-naca6_thickness.ads, ada/tests/naca6_thickness_tests.adb, ada/tests/naca6_thickness_tests.ads, ada/tests/test_runner.adb, docs/ada.md, docs/go.md, docs/worker-notes/demand-3710f12c64db4dde8b5a168ddc6cacda.md, go/README.md.
Ada committed. wasm next, then excel.
wasm lib.rs/js members added; need d.ts, docs (wasm.md, js/README.md), build+node test next.
wasm done+committed. excel next.
