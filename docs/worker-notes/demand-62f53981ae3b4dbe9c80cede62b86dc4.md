Plan: study JS binding (task 1) and Perl pilot; add Perl measured-call support, tests, docs. Thu Dec 24 03:48:09 AM UTC 2026
Plan fixed: new Measured.pm hooked into FFI::binding when a ref arg is seen; Error classes 8-10; test perl/t/05-measured.t; docs/perl.md section
Wrote Measured.pm, Error classes, FFI hook, t/05-measured.t, docs/perl.md section; cannot run (no FFI::Platypus here)
Final: committed; Perl tests/gate could not run here (no FFI::Platypus)
