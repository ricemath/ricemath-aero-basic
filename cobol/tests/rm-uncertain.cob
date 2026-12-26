      *> Checks of the -U copybook and the _propagate calls: every in-scope function, plain bits,
      *> covariance, exact inputs, invalid deviations, nominal errors, near-limit notes, notes at a
      *> corner, and the reference file tests/data/uncertain_reference.tsv.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RM-UNCERTAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIXTURE ASSIGN TO "tests/data/uncertain_reference.tsv"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FIXTURE.
       01 FIXTURE-LINE PIC X(1200).
       WORKING-STORAGE SECTION.
       COPY "rm-aerobasic.cpy".
       COPY "rm-aerobasic-work.cpy".
       COPY "rm-aerobasic-u.cpy".
       01 WS-FAILS PIC 9(4) COMP-5 VALUE 0.
       01 WS-CHECKS PIC 9(4) COMP-5 VALUE 0.
       01 WS-RC PIC S9(9) COMP-5.
       01 WS-EOF PIC 9 VALUE 0.
       01 WS-EDGE PIC S9(9) COMP-5 VALUE 0.
       01 WS-DESIG PIC S9(9) COMP-5 VALUE 221.
       01 WS-FOURIER PIC 9(9) COMP-5 VALUE 3.
       01 WS-IN-TXT PIC X(60).
       01 WS-NAME PIC X(40).
       01 WS-F-OUT PIC X(8).
       01 WS-F-VAL PIC X(300).
       01 WS-F-STD PIC X(300).
       01 WS-F-GRAD PIC X(600).
       01 WS-F-SD PIC X(100).
       01 WS-ORD PIC 9(4) COMP-5.
       01 WS-OUT-IX PIC 9(4) COMP-5.
       01 WS-J PIC 9(4) COMP-5.
       01 WS-N PIC 9(4) COMP-5.
       01 WS-REF-TABLE-U.
          05 WS-REF-U COMP-2 OCCURS 16 TIMES.
       01 WS-REF-SD COMP-2.
       01 WS-GOT COMP-2.
       01 WS-WANT COMP-2.
       01 WS-TOL COMP-2.
       01 WS-TXT PIC X(80).
       01 WS-HITS PIC 9(4) COMP-5.
       01 WS-NOTE-KIND PIC 9(9) COMP-5.
       01 WS-NOTE-ARG PIC 9(9) COMP-5.
       01 WS-ROWS PIC 9(4) COMP-5 VALUE 0.
       01 WS-PLAIN COMP-2.
       01 WS-A COMP-2.
       01 WS-B COMP-2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM CHECK-ALL-FUNCTIONS
           PERFORM CHECK-PLAIN-BITS
           PERFORM CHECK-COVARIANCE
           PERFORM CHECK-ERRORS
           PERFORM CHECK-NEAR-LIMIT
           PERFORM CHECK-CORNER
           PERFORM CHECK-REFERENCE
           DISPLAY "checks " WS-CHECKS " reference rows " WS-ROWS
                   " failures " WS-FAILS
           IF WS-FAILS = 0
               DISPLAY "COBOL UNCERTAIN PASSED"
           END-IF
           STOP RUN.

       LOAD-INPUTS.
      *> WS-IN-TXT holds the values; every deviation is 0.001
           MOVE 0 TO WS-N
           CALL STATIC "rm_cobol_scan_list"
               USING BY REFERENCE WS-IN-TXT RM-VALUES-TABLE-U
                     BY VALUE 4
               RETURNING WS-N
           PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 4
               MOVE 0.001 TO RM-STD-DEVS-U(WS-J)
           END-PERFORM.

       EXPECT-OK.
           ADD 1 TO WS-CHECKS
           IF WS-RC NOT = RM-OK
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL " WS-NAME " status " WS-RC " "
                       FUNCTION TRIM(RM-REASON)
           ELSE
               IF RM-OUT-NOTE-U(1) NOT = 0
                   ADD 1 TO WS-FAILS
                   DISPLAY "FAIL " WS-NAME " note " RM-OUT-NOTE-U(1)
               END-IF
           END-IF.

       CHECK-ALL-FUNCTIONS.
           MOVE "joukowski_cp" TO WS-NAME
           MOVE "0.05,0.05,0.1,1.0" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_joukowski_cp_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "joukowski_point" TO WS-NAME
           MOVE "0.05,0.05,1.0" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_joukowski_point_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "joukowski_lift" TO WS-NAME
           MOVE "0.05,0.05,0.1" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_joukowski_lift_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "elliptic_wing" TO WS-NAME
           MOVE "6.0,6.28,0.1" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_elliptic_wing_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca4_thickness" TO WS-NAME
           MOVE "0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_thickness_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca4_camber" TO WS-NAME
           MOVE "0.02,0.4,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_camber_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca4_surface" TO WS-NAME
           MOVE "0.02,0.4,0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_surface_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca4_thickness_max" TO WS-NAME
           MOVE "0.12" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_thickness_max_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca5_constants" TO WS-NAME
           MOVE "0.3,0.15" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca5_constants_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca5_camber" TO WS-NAME
           MOVE "0.3,0.15,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca5_camber_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca5_surface" TO WS-NAME
           MOVE "0.3,0.15,0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca5_surface_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca5_reflex_camber" TO WS-NAME
           MOVE "0.3,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca5_reflex_camber_propagate"
               USING BY VALUE WS-DESIG
                     BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca5_reflex_surface" TO WS-NAME
           MOVE "0.3,0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca5_reflex_surface_propagate"
               USING BY VALUE WS-DESIG
                     BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca6_mean_line" TO WS-NAME
           MOVE "0.5,0.6,0.7" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca6_mean_line_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "naca6_mean_line_g_h" TO WS-NAME
           MOVE "0.5" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca6_mean_line_g_h_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "thin_naca4" TO WS-NAME
           MOVE "0.02,0.4,0.05" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_thin_naca4_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "thin_naca4_fourier" TO WS-NAME
           MOVE "0.03,0.4" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_thin_naca4_fourier_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-FOURIER
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "thwaites_l_cb" TO WS-NAME
           MOVE "0.03" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_thwaites_l_cb_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "thwaites_h_cb" TO WS-NAME
           MOVE "0.03" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_thwaites_h_cb_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "kp_delta_star_ratio" TO WS-NAME
           MOVE "0.5" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_kp_delta_star_ratio_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "kp_theta_ratio" TO WS-NAME
           MOVE "0.5" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_kp_theta_ratio_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "kp_wall_shear_parameter" TO WS-NAME
           MOVE "0.5" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_kp_wall_shear_parameter_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "head_h1_cb" TO WS-NAME
           MOVE "1.9" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_head_h1_cb_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "head_entrainment_f_cb" TO WS-NAME
           MOVE "3.5" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_head_entrainment_f_cb_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "ludwieg_tillmann_cf" TO WS-NAME
           MOVE "1.4,3000" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_ludwieg_tillmann_cf_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "thwaites_lambda" TO WS-NAME
           MOVE "0.001,0.00001,2.5" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           MOVE 0.00005 TO RM-STD-DEVS-U(1)
           MOVE 0.0000005 TO RM-STD-DEVS-U(2)
           MOVE 0.1 TO RM-STD-DEVS-U(3)
           CALL STATIC "rm_aerobasic_thwaites_lambda_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "mach_from_impact_pressure" TO WS-NAME
           MOVE "13861.45,26436.0" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_mach_from_impact_pressure_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "cas_from_mach" TO WS-NAME
           MOVE "0.8,26436.0" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_cas_from_mach_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "tas_from_cas" TO WS-NAME
           MOVE "150.0,26436.0,223.15" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_tas_from_cas_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK
           MOVE "total_temperature" TO WS-NAME
           MOVE "223.15,0.8,0.9" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_total_temperature_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           PERFORM EXPECT-OK.

       CHECK-PLAIN-BITS.
      *> the nominal value of a -U call is the plain result bit for bit
           MOVE "0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_thickness"
               USING BY VALUE RM-VALUES-U(1) RM-VALUES-U(2) WS-EDGE
                     BY REFERENCE WS-PLAIN RM-ERROR
               RETURNING WS-RC
           CALL STATIC "rm_aerobasic_naca4_thickness_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           ADD 1 TO WS-CHECKS
           IF RM-OUT-VALUE-U(1) NOT = WS-PLAIN
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL plain bits of naca4_thickness"
           END-IF
           MOVE "0.02,0.4,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_camber"
               USING BY VALUE RM-VALUES-U(1) RM-VALUES-U(2) RM-VALUES-U(3)
                     BY REFERENCE RM-OUT-TABLE RM-ERROR
               RETURNING WS-RC
           CALL STATIC "rm_aerobasic_naca4_camber_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           ADD 2 TO WS-CHECKS
           IF RM-OUT-VALUE-U(1) NOT = RM-OUT(1)
               OR RM-OUT-VALUE-U(2) NOT = RM-OUT(2)
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL plain bits of naca4_camber"
           END-IF.

       RUN-THICKNESS.
           CALL STATIC "rm_aerobasic_naca4_thickness_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC.

       CHECK-STD-NEAR.
      *> WS-GOT is compared with WS-WANT at a relative 1e-12
           ADD 1 TO WS-CHECKS
           COMPUTE WS-TOL = 1.0E-12 * FUNCTION MAX(FUNCTION ABS(WS-WANT)
                                                    1.0E-300)
           IF FUNCTION ABS(WS-GOT - WS-WANT) > WS-TOL
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL " WS-NAME " got " WS-GOT " want " WS-WANT
           END-IF.

       CHECK-COVARIANCE.
           MOVE "thickness covariance" TO WS-NAME
           MOVE "0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           MOVE 0.001 TO RM-STD-DEVS-U(1)
           MOVE 0.01 TO RM-STD-DEVS-U(2)
      *> default: identity
           PERFORM RUN-THICKNESS
           COMPUTE WS-WANT = FUNCTION SQRT(
               (RM-GRAD-U(1) * 0.001) ** 2 + (RM-GRAD-U(2) * 0.01) ** 2)
           MOVE RM-OUT-STD-DEV-U(1) TO WS-GOT
           PERFORM CHECK-STD-NEAR
      *> explicit identity gives the same bits as the default
           MOVE RM-OUT-STD-DEV-U(1) TO WS-A
           MOVE 1 TO RM-CORR-U(1)
           MOVE 0 TO RM-CORR-U(2)
           MOVE 0 TO RM-CORR-U(3)
           MOVE 1 TO RM-CORR-U(4)
           CALL STATIC "rm_aerobasic_naca4_thickness_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                                  RM-CORR-TABLE-U
                     BY VALUE WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           ADD 1 TO WS-CHECKS
           IF RM-OUT-STD-DEV-U(1) NOT = WS-A
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL identity is not the default"
           END-IF
      *> fully correlated: the deviations add
           MOVE 1 TO RM-CORR-U(2)
           MOVE 1 TO RM-CORR-U(3)
           CALL STATIC "rm_aerobasic_naca4_thickness_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                                  RM-CORR-TABLE-U
                     BY VALUE WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           COMPUTE WS-WANT = FUNCTION ABS(
               RM-GRAD-U(1) * 0.001 + RM-GRAD-U(2) * 0.01)
           MOVE RM-OUT-STD-DEV-U(1) TO WS-GOT
           PERFORM CHECK-STD-NEAR
      *> partly exact: only the first input has a deviation
           MOVE 0 TO RM-STD-DEVS-U(2)
           PERFORM RUN-THICKNESS
           COMPUTE WS-WANT = FUNCTION ABS(RM-GRAD-U(1) * 0.001)
           MOVE RM-OUT-STD-DEV-U(1) TO WS-GOT
           PERFORM CHECK-STD-NEAR
      *> entirely exact: zero deviation
           MOVE 0 TO RM-STD-DEVS-U(1)
           PERFORM RUN-THICKNESS
           MOVE 0 TO WS-WANT
           MOVE RM-OUT-STD-DEV-U(1) TO WS-GOT
           PERFORM CHECK-STD-NEAR.

       CHECK-ERRORS.
           MOVE "0.12,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 3
               EVALUATE WS-J
                   WHEN 1 MOVE "-0.01" TO WS-TXT
                   WHEN 2 MOVE "inf" TO WS-TXT
                   WHEN 3 MOVE "nan" TO WS-TXT
               END-EVALUATE
               CALL STATIC "rm_cobol_scan_f64"
                   USING BY REFERENCE WS-TXT RM-STD-DEVS-U(1)
               PERFORM RUN-THICKNESS
               ADD 1 TO WS-CHECKS
               MOVE 0 TO WS-HITS
               INSPECT RM-REASON TALLYING WS-HITS
                   FOR ALL "standard deviation"
               IF RM-FIELD = SPACES
                   MOVE 0 TO WS-HITS
               END-IF
               IF FUNCTION MOD(WS-RC 256) NOT = RM-BAD-STD-DEV-U OR WS-HITS = 0
                   ADD 1 TO WS-FAILS
                   DISPLAY "FAIL bad std_dev " WS-J " status " WS-RC " " RM-FIELD
               END-IF
           END-PERFORM
      *> a nominal error keeps its reason
           MOVE "1.5,0.3" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           PERFORM RUN-THICKNESS
           ADD 1 TO WS-CHECKS
           IF FUNCTION MOD(WS-RC 256) NOT = RM-INVALID-INPUT
               OR FUNCTION TRIM(RM-REASON) = SPACES
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL nominal error status " WS-RC
           END-IF.

       CHECK-NEAR-LIMIT.
           MOVE "0.12,0.995" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           MOVE 0.01 TO RM-STD-DEVS-U(2)
           PERFORM RUN-THICKNESS
           ADD 1 TO WS-CHECKS
           COMPUTE WS-NOTE-KIND = FUNCTION MOD(RM-OUT-NOTE-U(1) 256)
           COMPUTE WS-NOTE-ARG = FUNCTION MOD(
               FUNCTION INTEGER-PART(RM-OUT-NOTE-U(1) / 256) 256)
           CALL STATIC "rm_cobol_note_text"
               USING BY VALUE RM-OUT-NOTE-U(1) BY REFERENCE WS-TXT
           MOVE 0 TO WS-HITS
           INSPECT WS-TXT TALLYING WS-HITS FOR ALL "standard deviations"
           IF WS-RC NOT = RM-OK OR WS-NOTE-KIND NOT = RM-NOTE-NEAR-LIMIT-U
               OR WS-NOTE-ARG NOT = 2 OR WS-HITS = 0
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL near limit " WS-RC " " WS-NOTE-KIND " "
                       WS-NOTE-ARG " " FUNCTION TRIM(WS-TXT)
           END-IF.

       CHECK-CORNER.
      *> x on the camber seam x = p: the call still succeeds and no output is an error
           MOVE "0.02,0.4,0.4" TO WS-IN-TXT
           PERFORM LOAD-INPUTS
           CALL STATIC "rm_aerobasic_naca4_camber_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           ADD 1 TO WS-CHECKS
           IF WS-RC NOT = RM-OK
               ADD 1 TO WS-FAILS
               DISPLAY "FAIL corner status " WS-RC
           END-IF
           DISPLAY "corner notes " RM-OUT-NOTE-U(1) " " RM-OUT-NOTE-U(2).

       CHECK-REFERENCE.
           OPEN INPUT FIXTURE
           PERFORM UNTIL WS-EOF = 1
               READ FIXTURE
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END PERFORM REPLAY-ROW
               END-READ
           END-PERFORM
           CLOSE FIXTURE.

       REPLAY-ROW.
           MOVE SPACES TO WS-NAME WS-F-OUT WS-F-VAL WS-F-STD
                          WS-F-GRAD WS-F-SD
           UNSTRING FIXTURE-LINE DELIMITED BY X"09"
               INTO WS-NAME WS-F-OUT WS-F-VAL WS-F-STD WS-F-GRAD
                    WS-F-SD
           END-UNSTRING
           MOVE 0 TO WS-N
           MOVE 0 TO WS-ORD
           IF WS-NAME(1:19) = "thin_naca4_fourier:"
               CALL STATIC "rm_cobol_scan_f64"
                   USING BY REFERENCE WS-NAME(20:) WS-WANT
               COMPUTE WS-ORD = WS-WANT
           END-IF
           CALL STATIC "rm_cobol_scan_f64"
               USING BY REFERENCE WS-F-OUT WS-WANT
           COMPUTE WS-OUT-IX = WS-WANT + 1
           CALL STATIC "rm_cobol_scan_list"
               USING BY REFERENCE WS-F-VAL RM-VALUES-TABLE-U BY VALUE 4
               RETURNING WS-N
           CALL STATIC "rm_cobol_scan_list"
               USING BY REFERENCE WS-F-STD RM-STD-DEVS-TABLE-U BY VALUE 4
               RETURNING WS-J
           CALL STATIC "rm_cobol_scan_list"
               USING BY REFERENCE WS-F-GRAD WS-REF-TABLE-U BY VALUE 16
               RETURNING WS-J
           CALL STATIC "rm_cobol_scan_f64"
               USING BY REFERENCE WS-F-SD WS-REF-SD
           MOVE 0 TO WS-RC
           MOVE 1 TO WS-HITS
           EVALUATE TRUE
               WHEN WS-NAME = "naca6_mean_line_g_h"
                   CALL STATIC "rm_aerobasic_naca6_mean_line_g_h_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "naca6_mean_line"
                   CALL STATIC "rm_aerobasic_naca6_mean_line_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "thin_naca4"
                   CALL STATIC "rm_aerobasic_thin_naca4_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "thwaites_l_cb"
                   CALL STATIC "rm_aerobasic_thwaites_l_cb_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "thwaites_h_cb"
                   CALL STATIC "rm_aerobasic_thwaites_h_cb_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "kp_delta_star_ratio"
                   CALL STATIC "rm_aerobasic_kp_delta_star_ratio_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "kp_theta_ratio"
                   CALL STATIC "rm_aerobasic_kp_theta_ratio_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "kp_wall_shear_parameter"
                   CALL STATIC "rm_aerobasic_kp_wall_shear_parameter_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "head_h1_cb"
                   CALL STATIC "rm_aerobasic_head_h1_cb_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "head_entrainment_f_cb"
                   CALL STATIC "rm_aerobasic_head_entrainment_f_cb_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "ludwieg_tillmann_cf"
                   CALL STATIC "rm_aerobasic_ludwieg_tillmann_cf_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-NAME = "thwaites_lambda"
                   CALL STATIC "rm_aerobasic_thwaites_lambda_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN WS-ORD > 0
                   CALL STATIC "rm_aerobasic_thin_naca4_fourier_propagate"
                       USING BY REFERENCE RM-VALUES-TABLE-U
                                          RM-STD-DEVS-TABLE-U
                             BY VALUE RM-NO-CORR-U WS-ORD
                             BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U
                                          RM-ERROR
                       RETURNING WS-RC
               WHEN OTHER
                   MOVE 0 TO WS-HITS
           END-EVALUATE
           IF WS-HITS = 1
               ADD 1 TO WS-ROWS
               IF WS-RC NOT = RM-OK
                   ADD 1 TO WS-FAILS
                   DISPLAY "FAIL reference status " WS-NAME
               ELSE
                   MOVE RM-OUT-STD-DEV-U(WS-OUT-IX) TO WS-GOT
                   MOVE WS-REF-SD TO WS-WANT
                   PERFORM CHECK-STD-NEAR
                   PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-N
                       COMPUTE WS-GOT = RM-GRAD-U((WS-OUT-IX - 1) * WS-N
                                                  + WS-J)
                       MOVE WS-REF-U(WS-J) TO WS-WANT
                       PERFORM CHECK-STD-NEAR
                   END-PERFORM
               END-IF
           END-IF.
       END PROGRAM RM-UNCERTAIN.
