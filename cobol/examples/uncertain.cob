      *> Half thickness of a NACA 0012 airfoil at 30 percent of the chord, with measured inputs.
      *> The second call puts x near the trailing edge, so its note is a near-limit warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNCERTAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "rm-aerobasic.cpy".
       COPY "rm-aerobasic-u.cpy".
       01 WS-EDGE PIC S9(9) COMP-5 VALUE 0.
       01 WS-RC PIC S9(9) COMP-5.
       01 WS-SHOW PIC 9.99999999.
       01 WS-TEXT PIC X(80).
       LINKAGE SECTION.
       01 RM-NOTE-TEXT-U PIC X(80).
       PROCEDURE DIVISION.
           MOVE 0.12 TO RM-VALUES-U(1)
           MOVE 0.001 TO RM-STD-DEVS-U(1)
           MOVE 0.3 TO RM-VALUES-U(2)
           MOVE 0.01 TO RM-STD-DEVS-U(2)
           PERFORM CALL-AND-SHOW
           MOVE 0.995 TO RM-VALUES-U(2)
           PERFORM CALL-AND-SHOW
           STOP RUN.

       CALL-AND-SHOW.
           CALL STATIC "rm_aerobasic_naca4_thickness_propagate"
               USING BY REFERENCE RM-VALUES-TABLE-U RM-STD-DEVS-TABLE-U
                     BY VALUE RM-NO-CORR-U WS-EDGE
                     BY REFERENCE RM-OUT-TABLE-U RM-GRAD-TABLE-U RM-ERROR
               RETURNING WS-RC
           IF WS-RC NOT = RM-OK
               DISPLAY "error " WS-RC " " FUNCTION TRIM(RM-REASON)
               STOP RUN
           END-IF
           MOVE RM-OUT-VALUE-U(1) TO WS-SHOW
           DISPLAY "half thickness " WS-SHOW
           MOVE RM-OUT-STD-DEV-U(1) TO WS-SHOW
           DISPLAY "std_dev " WS-SHOW
           CALL STATIC "rm_aero_basic_note_text"
               USING BY VALUE RM-OUT-NOTE-U(1)
               RETURNING RM-NOTE-PTR-U
           SET ADDRESS OF RM-NOTE-TEXT-U TO RM-NOTE-PTR-U
      *> the text ends at the first NUL byte
           MOVE SPACES TO WS-TEXT
           UNSTRING RM-NOTE-TEXT-U DELIMITED BY X"00" INTO WS-TEXT
           END-UNSTRING
           DISPLAY "note " FUNCTION TRIM(WS-TEXT).
