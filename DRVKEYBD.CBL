       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRVKEYBD.
      *----------------------------------------------------------------*
      * DRVKEYBD - Sample driver showing how to CALL CHKKEYBD.        *
      * Replace the MOVE examples with your database field.           *
      * Compile CHKKEYBD first, then this program, then run it.       *
      *----------------------------------------------------------------*
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. RM-COBOL.
       OBJECT-COMPUTER. RM-COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Field under test (same size as CHKKEYBD linkage text)
       01  WS-TEST-TEXT          PIC X(256) VALUE SPACES.
      * Results returned by CHKKEYBD
       01  WS-VALID-FLAG         PIC X     VALUE SPACE.
       01  WS-BAD-POS            PIC 9(4)  VALUE ZERO.
      * Display helper for the bad position
       01  WS-DISP-POS           PIC ZZZ9.

       PROCEDURE DIVISION.
       A000-MAIN.
      *---- Test 1: keyboard-legal ASCII (expect FLAG=Y POS=0000) ----*
           MOVE SPACES TO WS-TEST-TEXT.
           MOVE "ABC xyz 0123 !@#$%^&*()_-+=[]{}|;:',.<>/?`~"
             TO WS-TEST-TEXT.
           PERFORM B000-CALL-CHECK.
           DISPLAY "TEST 1 (printable ASCII): FLAG=" WS-VALID-FLAG
               " POS=" WS-BAD-POS.

      *---- Test 2: embedded Tab X"09" (expect FLAG=N POS=0005) ------*
           MOVE SPACES TO WS-TEST-TEXT.
           MOVE "GOOD" TO WS-TEST-TEXT.
           MOVE X"09" TO WS-TEST-TEXT (5:1).
           MOVE "TEXT" TO WS-TEST-TEXT (6:4).
           PERFORM B000-CALL-CHECK.
           DISPLAY "TEST 2 (embedded Tab):    FLAG=" WS-VALID-FLAG
               " POS=" WS-BAD-POS.

      *---- Test 3: CR then LF (expect FLAG=N POS=0005) --------------*
           MOVE SPACES TO WS-TEST-TEXT.
           MOVE "LINE" TO WS-TEST-TEXT.
           MOVE X"0D" TO WS-TEST-TEXT (5:1).
           MOVE X"0A" TO WS-TEST-TEXT (6:1).
           PERFORM B000-CALL-CHECK.
           DISPLAY "TEST 3 (CR/LF):           FLAG=" WS-VALID-FLAG
               " POS=" WS-BAD-POS.

      *---- Test 4: extended/high-bit byte (expect FLAG=N POS=0006) --*
           MOVE SPACES TO WS-TEST-TEXT.
           MOVE "PRICE" TO WS-TEST-TEXT.
           MOVE X"A3" TO WS-TEST-TEXT (6:1).
           PERFORM B000-CALL-CHECK.
           DISPLAY "TEST 4 (extended ASCII):  FLAG=" WS-VALID-FLAG
               " POS=" WS-BAD-POS.

           STOP RUN.

      *----------------------------------------------------------------*
      * Call CHKKEYBD; on failure show 1-based position of first bad  *
      *----------------------------------------------------------------*
       B000-CALL-CHECK.
           CALL "CHKKEYBD" USING WS-TEST-TEXT
                                 WS-VALID-FLAG
                                 WS-BAD-POS.
           IF WS-VALID-FLAG = "N"
               MOVE WS-BAD-POS TO WS-DISP-POS
               DISPLAY "  -> first invalid position =" WS-DISP-POS
           END-IF.
