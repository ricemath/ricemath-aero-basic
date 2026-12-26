      *> Replays the fixture files of tests/data through the C library with CALL,
      *> checks one invalid input, and calls version, kind and f32 functions.
      *> Bound of the O files: k * epsilon * max(0.01, abs(o)), epsilon = 2^-52.
      *> Bound of vlm_general: 1e-10 * max(abs(value), 1e-3) (relative).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RM-REPLAY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIXTURE ASSIGN TO DYNAMIC WS-FILE-NAME
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FIXTURE.
       01 FIXTURE-LINE PIC X(1200).
       WORKING-STORAGE SECTION.
       COPY "rm-aerobasic.cpy".
       COPY "rm-aerobasic-work.cpy".
       01 WS-FILE-NAME PIC X(80).
       01 WS-LAYOUT PIC 9 VALUE 0.
       01 WS-EOF PIC 9 VALUE 0.
       01 WS-F-TABLE.
          05 WS-F PIC X(1000) OCCURS 8 TIMES.
       01 WS-FN PIC X(40).
       01 WS-ARGS PIC X(1000).
       01 WS-ARGS-LEN PIC 9(4) COMP-5.
       01 WS-IDX-TXT PIC X(8).
       01 WS-K-TXT PIC X(40).
       01 WS-TXT PIC X(80).
       01 WS-BUF PIC X(82).
       01 WS-VAL COMP-2.
       01 WS-VAL-BYTES REDEFINES WS-VAL PIC X(8).
       01 WS-NEG-ZERO PIC X(8) VALUE X"0000000000000080".
       01 WS-ORACLE COMP-2.
       01 WS-K COMP-2.
       01 WS-BOUND COMP-2.
       01 WS-DIFF COMP-2.
       01 WS-ABS COMP-2.
       01 WS-EPS COMP-2 VALUE 2.220446049250313E-16.
       01 WS-IDX PIC 9(4) COMP-5.
       01 WS-RC PIC S9(9) COMP-5.
       01 WS-COSINE PIC 9.
       01 WS-ZERO COMP-2 VALUE 0.
       01 WS-ONE PIC 9(18) COMP-5 VALUE 1.
       01 WS-TWO PIC 9(18) COMP-5 VALUE 2.
       01 WS-SIX COMP-2 VALUE 6.
       01 WS-PTR PIC 9(4) COMP-5.
       01 WS-CNT PIC 9(4) COMP-5.
       01 WS-I PIC 9(4) COMP-5.
       01 WS-DELIM PIC X.
       01 WS-SRC PIC X(1000).
       01 WS-SRC-LEN PIC 9(4) COMP-5.
       01 WS-TOK PIC X(80).
       01 WS-D PIC S9(9) COMP-5.
       01 WS-TE PIC S9(9) COMP-5.
       01 WS-N PIC 9(18) COMP-5.
       01 WS-N2 PIC 9(18) COMP-5.
       01 WS-NS PIC 9(18) COMP-5.
       01 WS-NR PIC 9(18) COMP-5.
       01 WS-SL PIC 9(18) COMP-5.
       01 WS-WORK-LEN PIC 9(18) COMP-5.
       01 WS-SPACING PIC S9(9) COMP-5.
       01 WS-STEPS PIC 9(9) COMP-5 VALUE 20000.
       01 WS-DAMP COMP-2 VALUE 0.025.
       01 WS-TOLL COMP-2.
       01 WS-ENTRY PROCEDURE-POINTER.
       01 WS-F32 COMP-1.
       01 WS-ROWS PIC 9(6) VALUE 0.
       01 WS-FAILS PIC 9(6) VALUE 0.
       01 WS-LIMIT COMP-2.
       01 WS-VERSION-PTR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "tests/data/lifting_line_general.tsv" TO WS-FILE-NAME
           MOVE 1 TO WS-LAYOUT
           PERFORM REPLAY-FILE
           MOVE "tests/data/naca5_reflexed.tsv" TO WS-FILE-NAME
           MOVE 2 TO WS-LAYOUT
           PERFORM REPLAY-FILE
           MOVE "tests/data/naca6.tsv" TO WS-FILE-NAME
           MOVE 2 TO WS-LAYOUT
           PERFORM REPLAY-FILE
           MOVE "tests/data/naca6_thickness.tsv" TO WS-FILE-NAME
           MOVE 4 TO WS-LAYOUT
           PERFORM REPLAY-FILE
           MOVE "tests/data/vlm_general.tsv" TO WS-FILE-NAME
           MOVE 3 TO WS-LAYOUT
           PERFORM REPLAY-FILE
           PERFORM CHECK-INVALID
           PERFORM CHECK-THETA
           PERFORM CHECK-OTHERS
           DISPLAY "rows replayed: " WS-ROWS " failures: " WS-FAILS
           IF WS-FAILS > 0 OR WS-ROWS < 400
               DISPLAY "COBOL TEST FAILED"
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "COBOL TEST PASSED"
           END-IF
           STOP RUN.

       REPLAY-FILE.
           MOVE 0 TO WS-EOF
           OPEN INPUT FIXTURE
           PERFORM UNTIL WS-EOF = 1
               READ FIXTURE
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END PERFORM ONE-LINE
               END-READ
           END-PERFORM
           CLOSE FIXTURE.

       ONE-LINE.
           IF FIXTURE-LINE(1:1) = "#" OR FIXTURE-LINE(1:8) = "function"
               EXIT PARAGRAPH
           END-IF
           MOVE SPACES TO WS-F-TABLE
           UNSTRING FIXTURE-LINE DELIMITED BY X"09"
               INTO WS-F(1) WS-F(2) WS-F(3) WS-F(4) WS-F(5) WS-F(6)
                    WS-F(7) WS-F(8)
           END-UNSTRING
           MOVE WS-F(1) TO WS-FN
           EVALUATE WS-LAYOUT
               WHEN 1
                   MOVE WS-F(4) TO WS-ARGS
                   MOVE WS-F(5) TO WS-IDX-TXT
                   MOVE WS-F(6) TO WS-TXT
                   MOVE WS-F(8) TO WS-K-TXT
               WHEN 2
               WHEN 4
                   MOVE WS-F(3) TO WS-ARGS
                   MOVE WS-F(4) TO WS-IDX-TXT
                   MOVE WS-F(5) TO WS-TXT
                   MOVE WS-F(6) TO WS-K-TXT
               WHEN OTHER
                   MOVE WS-F(3) TO WS-ARGS
                   MOVE WS-F(4) TO WS-IDX-TXT
                   MOVE WS-F(5) TO WS-TXT
                   MOVE SPACES TO WS-K-TXT
           END-EVALUATE
           COMPUTE WS-IDX = FUNCTION NUMVAL(WS-IDX-TXT) + 1
           PERFORM SCAN-TEXT
           MOVE WS-VAL TO WS-ORACLE
           IF WS-LAYOUT = 3
               MOVE 0 TO WS-K
           ELSE
               MOVE WS-K-TXT TO WS-TXT
               PERFORM SCAN-TEXT
               MOVE WS-VAL TO WS-K
           END-IF
      *> restore the oracle text scan: WS-ORACLE holds it
           MOVE WS-ARGS TO WS-SRC
           MOVE "," TO WS-DELIM
           PERFORM SPLIT-NUMBERS
           MOVE 0 TO WS-RC
           EVALUATE FUNCTION TRIM(WS-FN)
               WHEN "lifting_line_general"
                   PERFORM CALL-LL-GENERAL
               WHEN "lifting_line_nonlinear"
                   PERFORM CALL-LL-NONLINEAR
               WHEN "naca5_reflex_constants"
                   MOVE RM-NUM(1) TO WS-D
                   CALL STATIC "rm_aerobasic_naca5_reflex_constants"
                       USING BY VALUE WS-D
                             BY REFERENCE RM-OUT-TABLE RM-ERROR
                       RETURNING WS-RC
               WHEN "naca5_reflex_camber"
                   MOVE RM-NUM(1) TO WS-D
                   CALL STATIC "rm_aerobasic_naca5_reflex_camber"
                       USING BY VALUE WS-D RM-NUM(2) RM-NUM(3)
                             BY REFERENCE RM-OUT-TABLE RM-ERROR
                       RETURNING WS-RC
               WHEN "naca5_reflex_surface"
                   MOVE RM-NUM(1) TO WS-D
                   MOVE RM-NUM(5) TO WS-TE
                   CALL STATIC "rm_aerobasic_naca5_reflex_surface"
                       USING BY VALUE WS-D RM-NUM(2) RM-NUM(3) RM-NUM(4)
                                      WS-TE
                             BY REFERENCE RM-OUT-TABLE RM-ERROR
                       RETURNING WS-RC
               WHEN "naca6_mean_line"
                   CALL STATIC "rm_aerobasic_naca6_mean_line"
                       USING BY VALUE RM-NUM(1) RM-NUM(2) RM-NUM(3)
                             BY REFERENCE RM-OUT-TABLE RM-ERROR
                       RETURNING WS-RC
               WHEN "naca6_mean_line_g_h"
                   CALL STATIC "rm_aerobasic_naca6_mean_line_g_h"
                       USING BY VALUE RM-NUM(1)
                             BY REFERENCE RM-OUT-TABLE RM-ERROR
                       RETURNING WS-RC
               WHEN "naca6_thickness"
      *> the file holds thickness and place in percent of the chord
                   MOVE RM-NUM(1) TO WS-D
                   COMPUTE RM-NUM(2) = RM-NUM(2) / 100
                   COMPUTE RM-NUM(3) = RM-NUM(3) / 100
                   CALL STATIC "rm_aerobasic_naca6_thickness"
                       USING BY VALUE WS-D RM-NUM(2) RM-NUM(3)
                             BY REFERENCE RM-OUT-TABLE RM-ERROR
                       RETURNING WS-RC
               WHEN "vlm_general"
                   PERFORM CALL-VLM-GENERAL
               WHEN OTHER
                   DISPLAY "unknown function " WS-FN
                   ADD 1 TO WS-FAILS
                   EXIT PARAGRAPH
           END-EVALUATE
           ADD 1 TO WS-ROWS
           IF WS-RC NOT = 0
               DISPLAY "status " WS-RC " for " FUNCTION TRIM(WS-FN) " "
                       FUNCTION TRIM(WS-ARGS(1:60))
               ADD 1 TO WS-FAILS
               EXIT PARAGRAPH
           END-IF
           PERFORM COMPARE-ONE.

       COMPARE-ONE.
           MOVE RM-OUT(WS-IDX) TO WS-VAL
      *> GnuCOBOL arithmetic gives garbage for IEEE negative zero: make it +0.
      *> Bytes of -0.0 on a little-endian machine: 7 zero bytes then X"80".
           IF WS-VAL-BYTES = WS-NEG-ZERO
               MOVE 0 TO WS-VAL
           END-IF
           COMPUTE WS-DIFF = WS-VAL - WS-ORACLE
           IF WS-DIFF < 0
               COMPUTE WS-DIFF = 0 - WS-DIFF
           END-IF
           MOVE WS-ORACLE TO WS-ABS
           IF WS-ABS < 0
               COMPUTE WS-ABS = 0 - WS-ABS
           END-IF
           IF WS-LAYOUT = 3
               IF WS-ABS < 0.001
                   MOVE 0.001 TO WS-ABS
               END-IF
               COMPUTE WS-BOUND = 1.0E-10 * WS-ABS
           ELSE
               IF WS-LAYOUT = 4
                   COMPUTE WS-BOUND = WS-K * 1.0E-5
               ELSE
                   IF WS-ABS < 0.01
                       MOVE 0.01 TO WS-ABS
                   END-IF
                   COMPUTE WS-BOUND = WS-K * WS-EPS * WS-ABS
               END-IF
           END-IF
           IF WS-DIFF > WS-BOUND
               DISPLAY "DBG " WS-DIFF " " WS-BOUND " " WS-K " " WS-ABS
               DISPLAY "MISMATCH " FUNCTION TRIM(WS-FN) " "
                       FUNCTION TRIM(WS-ARGS(1:60)) " index " WS-IDX
                       " got " WS-VAL " want " WS-ORACLE
               ADD 1 TO WS-FAILS
           END-IF.

       CALL-LL-GENERAL.
           COMPUTE WS-N = WS-CNT - 4
           COMPUTE WS-WORK-LEN = WS-N * (WS-N + 1)
           CALL STATIC "rm_aerobasic_lifting_line_general"
               USING BY VALUE RM-NUM(1) RM-NUM(2)
                     BY REFERENCE RM-NUM(5)
                     BY VALUE WS-N RM-NUM(3)
                     BY REFERENCE RM-WORK-TABLE
                     BY VALUE WS-WORK-LEN
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC.

       CALL-LL-NONLINEAR.
           COMPUTE WS-N = WS-CNT - 4
           COMPUTE WS-WORK-LEN = 2 * WS-N
           COMPUTE WS-TOLL = WS-EPS * 0.5
           SET WS-ENTRY TO ENTRY "RM-SECTION"
           CALL STATIC "rm_cobol_lifting_line_nonlinear"
               USING BY VALUE RM-NUM(1) RM-NUM(2)
                     BY REFERENCE RM-NUM(5)
                     BY VALUE WS-N
                     BY VALUE WS-ENTRY
                     BY REFERENCE RM-NUM(3)
                     BY VALUE WS-DAMP WS-TOLL WS-STEPS
                     BY REFERENCE RM-WORK-TABLE
                     BY VALUE WS-WORK-LEN
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC.

       CALL-VLM-GENERAL.
      *> args: ar,taper,sweep,alpha,dihedral,strips,rows,spacing,xref,zref,slopes
           MOVE RM-NUM(6) TO WS-NS
           MOVE RM-NUM(7) TO WS-NR
           MOVE 0 TO WS-SPACING
           IF WS-COSINE = 1
               MOVE 1 TO WS-SPACING
           END-IF
           MOVE RM-NUM(9) TO RM-REF(1)
           MOVE RM-NUM(10) TO RM-REF(2)
           COMPUTE WS-N2 = WS-NS * WS-NR
           COMPUTE WS-WORK-LEN = WS-N2 * (WS-N2 + 1)
           CALL STATIC "rm_aerobasic_vlm_general"
               USING BY VALUE RM-NUM(1) RM-NUM(2) RM-NUM(3) RM-NUM(4)
                             WS-NS WS-NR WS-SPACING RM-NUM(5)
                     BY REFERENCE RM-SLOPE-TABLE
                     BY VALUE WS-SL
                     BY REFERENCE RM-REF-TABLE RM-WORK-TABLE
                     BY VALUE WS-WORK-LEN
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC.

       SCAN-TEXT.
      *> one decimal token in WS-TXT to a double in WS-VAL
           MOVE SPACES TO WS-BUF
           STRING FUNCTION TRIM(WS-TXT) X"00" DELIMITED BY SIZE
               INTO WS-BUF
           CALL STATIC "rm_cobol_scan_f64" USING WS-BUF WS-VAL.

       SPLIT-NUMBERS.
      *> WS-SRC split at commas; numbers to RM-NUM, count to WS-CNT.
      *> For vlm_general: token 8 is the spacing text, the rest are slopes.
           MOVE 0 TO WS-CNT
           MOVE 0 TO WS-COSINE
           MOVE 0 TO WS-SL
           MOVE 1 TO WS-PTR
           COMPUTE WS-SRC-LEN =
               FUNCTION LENGTH(FUNCTION TRIM(WS-SRC TRAILING))
           PERFORM UNTIL WS-PTR > WS-SRC-LEN
                   OR (WS-LAYOUT = 3 AND WS-CNT = 10)
               MOVE SPACES TO WS-TOK
               UNSTRING WS-SRC DELIMITED BY ","
                   INTO WS-TOK WITH POINTER WS-PTR
               END-UNSTRING
               ADD 1 TO WS-CNT
               IF WS-LAYOUT = 3 AND WS-CNT = 8
                   IF WS-TOK(1:6) = "cosine"
                       MOVE 1 TO WS-COSINE
                   END-IF
                   MOVE "0" TO WS-TOK
               END-IF
               MOVE WS-TOK TO WS-TXT
               PERFORM SCAN-TEXT
               MOVE WS-VAL TO RM-NUM(WS-CNT)
           END-PERFORM
           IF WS-LAYOUT = 3 AND WS-SRC(WS-PTR:1) NOT = "-"
               PERFORM SPLIT-SLOPES
           END-IF.

       SPLIT-SLOPES.
      *> slopes separated by semicolons, from WS-PTR to the end of WS-SRC
           PERFORM UNTIL WS-PTR > WS-SRC-LEN
               MOVE SPACES TO WS-TOK
               UNSTRING WS-SRC DELIMITED BY ";"
                   INTO WS-TOK WITH POINTER WS-PTR
               END-UNSTRING
               ADD 1 TO WS-SL
               MOVE WS-TOK TO WS-TXT
               PERFORM SCAN-TEXT
               MOVE WS-VAL TO RM-SLOPE(WS-SL)
           END-PERFORM.

       CHECK-INVALID.
      *> aspect ratio 0 is invalid: kind INVALID-INPUT and argument position 1
           MOVE 0.1 TO RM-NUM(1)
           MOVE 0 TO RM-NUM(2)
           CALL STATIC "rm_aerobasic_lifting_line_general"
               USING BY VALUE WS-ZERO RM-NUM(2)
                     BY REFERENCE RM-NUM(1)
                     BY VALUE WS-ONE WS-SIX
                     BY REFERENCE RM-WORK-TABLE
                     BY VALUE WS-TWO
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           CALL STATIC "rm_aerobasic_error_kind" USING BY VALUE WS-RC
               RETURNING WS-D
           DISPLAY "invalid input: code " WS-RC " kind " WS-D " field "
                   FUNCTION TRIM(RM-FIELD)
           IF WS-D NOT = RM-INVALID-INPUT OR RM-CODE NOT = WS-RC
              OR RM-FIELD(1:12) NOT = "aspect_ratio"
               DISPLAY "invalid input check failed"
               ADD 1 TO WS-FAILS
           END-IF
      *> family 62 is no 6-series family: kind INVALID-INPUT
           MOVE 62 TO WS-D
           MOVE 0.12 TO RM-NUM(2)
           MOVE 0.5 TO RM-NUM(3)
           CALL STATIC "rm_aerobasic_naca6_thickness"
               USING BY VALUE WS-D RM-NUM(2) RM-NUM(3)
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           CALL STATIC "rm_aerobasic_error_kind" USING BY VALUE WS-RC
               RETURNING WS-D
           IF WS-D NOT = RM-INVALID-INPUT
               DISPLAY "naca6 invalid family check failed"
               ADD 1 TO WS-FAILS
           END-IF.

       CHECK-THETA.
      *> thwaites_theta: constant edge speed U = 10 and nu = 1.5e-5 give
      *> theta = sqrt(0.45 * nu * x / U) at x = 1 (relative bound 1e-12); then nu = 0
      *> is invalid input with the field name nu, and the program goes on.
           MOVE 0 TO RM-NUM(1)
           MOVE 0.5 TO RM-NUM(2)
           MOVE 1 TO RM-NUM(3)
           MOVE 10 TO RM-NUM(4) RM-NUM(5) RM-NUM(6)
           MOVE 3 TO WS-N
           MOVE 0.000015 TO WS-LIMIT
           CALL STATIC "rm_aerobasic_thwaites_theta"
               USING BY REFERENCE RM-NUM(1) RM-NUM(4)
                     BY VALUE WS-N WS-LIMIT
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           COMPUTE WS-ORACLE = FUNCTION SQRT(0.45 * WS-LIMIT / 10)
           COMPUTE WS-DIFF = RM-OUT(1) - WS-ORACLE
           IF WS-DIFF < 0
               COMPUTE WS-DIFF = 0 - WS-DIFF
           END-IF
           ADD 1 TO WS-ROWS
           IF WS-RC NOT = 0 OR WS-DIFF > 1.0E-12 * WS-ORACLE
               DISPLAY "thwaites_theta mismatch: " RM-OUT(1)
               ADD 1 TO WS-FAILS
           END-IF
           CALL STATIC "rm_aerobasic_thwaites_theta"
               USING BY REFERENCE RM-NUM(1) RM-NUM(4)
                     BY VALUE WS-N WS-ZERO
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           CALL STATIC "rm_aerobasic_error_kind" USING BY VALUE WS-RC
               RETURNING WS-D
           DISPLAY "thwaites_theta invalid: code " WS-RC " field "
                   FUNCTION TRIM(RM-FIELD)
           IF WS-D NOT = RM-INVALID-INPUT OR RM-FIELD(1:2) NOT = "nu"
               DISPLAY "thwaites_theta invalid input check failed"
               ADD 1 TO WS-FAILS
           END-IF.

       CHECK-OTHERS.
      *> the other 6-series forms give a positive result for a valid input
           MOVE 64 TO WS-D
           CALL STATIC "rm_aerobasic_naca6_thickness_max"
               USING BY VALUE WS-D
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           IF WS-RC NOT = 0 OR RM-OUT(1) < 0.3
               DISPLAY "naca6_thickness_max check failed"
               ADD 1 TO WS-FAILS
           END-IF
           MOVE 63 TO WS-D
           MOVE 0.09 TO RM-NUM(2)
           CALL STATIC "rm_aerobasic_naca6_leading_edge_radius"
               USING BY VALUE WS-D RM-NUM(2)
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           IF WS-RC NOT = 0 OR RM-OUT(1) <= 0
               DISPLAY "naca6_leading_edge_radius check failed"
               ADD 1 TO WS-FAILS
           END-IF
           MOVE 64 TO WS-D
           MOVE 0.12 TO RM-NUM(2)
           MOVE 1 TO RM-NUM(3)
           MOVE 0.4 TO RM-NUM(4)
           MOVE 0.5 TO RM-NUM(5)
           CALL STATIC "rm_aerobasic_naca6_surface"
               USING BY VALUE WS-D RM-NUM(2) RM-NUM(3) RM-NUM(4)
                                RM-NUM(5)
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           IF WS-RC NOT = 0 OR RM-OUT(2) <= 0
               DISPLAY "naca6_surface check failed"
               ADD 1 TO WS-FAILS
           END-IF
      *> the version text; the f32 functions are named in cobol/README.md
           CALL STATIC "rm_aerobasic_version" RETURNING WS-VERSION-PTR
           IF WS-VERSION-PTR = NULL
               ADD 1 TO WS-FAILS
           END-IF.
       END PROGRAM RM-REPLAY.

      *> The section function of the nonlinear rows: slope * a / (1 + beta * a * a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RM-SECTION.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-STATION PIC 9(18) COMP-5.
       01 L-ANGLE COMP-2.
       01 L-RESULT COMP-2.
       01 L-PARAMS.
          05 L-SLOPE COMP-2.
          05 L-BETA COMP-2.
       PROCEDURE DIVISION USING L-STATION L-ANGLE L-RESULT L-PARAMS.
           COMPUTE L-RESULT = L-SLOPE * L-ANGLE
                            / (1 + L-BETA * L-ANGLE * L-ANGLE)
           GOBACK.
       END PROGRAM RM-SECTION.
