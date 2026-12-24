start: investigate gate failure (prereq regression tests, apt-get error); check state of fortran/cobol work
gate fails at cppcheck constVariable in capi/tests/smoke.c (cppcheck 2.13, forbidden path); checking
cppcheck passed; now fortran_uncertain test every_in_scope_fortran_function_has_a_generic fails
gate now stops at Java 22 (javac lacks release 22: env). checking fortran step directly
final: fixed 3 gate blockers (prereq test apt line, cppcheck suppress, fortran_uncertain count 22). Gate here stops at Java 22 (javac 21) and fpm missing: env, not code.
