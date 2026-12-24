      *> Half thickness of a NACA 0012 airfoil at 30 percent of the chord.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THICKNESS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "rm-aerobasic.cpy".
       01 WS-T COMP-2 VALUE 0.12.
       01 WS-X COMP-2 VALUE 0.3.
       01 WS-EDGE PIC S9(9) COMP-5 VALUE 0.
       01 WS-OUT COMP-2.
       01 WS-RC PIC S9(9) COMP-5.
       01 WS-SHOW PIC 9.9999999.
       PROCEDURE DIVISION.
           CALL STATIC "rm_aerobasic_naca4_thickness"
               USING BY VALUE WS-T WS-X WS-EDGE
                     BY REFERENCE WS-OUT RM-ERROR
               RETURNING WS-RC
           IF WS-RC NOT = RM-OK
               DISPLAY "error " WS-RC " " FUNCTION TRIM(RM-REASON)
               STOP RUN
           END-IF
           MOVE WS-OUT TO WS-SHOW
           DISPLAY "half thickness " WS-SHOW
           STOP RUN.
