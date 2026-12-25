Feature: Airspeed and viscosity functions in C, C# and MATLAB/Octave
  Scenario: C, C# and MATLAB/Octave cover every function of the note
    Given the function list in docs/expansion/airspeed-conversions-and-viscosity-rs.md
    When the C, C# and MATLAB/Octave bindings and their pages are checked against it
    Then each language has every function or its page names it with the reason, and the note names Java, Python, Perl, R, Fortran, COBOL and the Excel XLL as languages without them

  Scenario: C, C# and MATLAB/Octave replay the reference files and report an invalid input
    Given tests/fixtures/airspeed.tsv
    When the tests of capi/tests/airspeed.rs, csharp/tests/Program.cs and matlab/tests/test_replay.m run
    Then each language replays the rows with the tolerance of the Rust test and one invalid input gives invalid_input
