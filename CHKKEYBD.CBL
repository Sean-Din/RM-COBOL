       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHKKEYBD.
      *----------------------------------------------------------------*
      * CHKKEYBD - Detect non-keyboard characters in a text field.    *
      * Valid range: ASCII 32-126 (space through tilde).              *
      * Rejects: Tab, CR, LF, other controls, and bytes above 126.    *
      * Classic COBOL 85 syntax for RM-COBOL (no FUNCTION verbs).     *
      *                                                                *
      * CALL "CHKKEYBD" USING text-field  valid-flag  bad-pos         *
      *   text-field : PIC X(256) - SPACE-fill unused bytes first     *
      *   valid-flag : PIC X      - returns "Y" or "N"                *
      *   bad-pos    : PIC 9(4)   - 1-based first bad pos, or 0       *
      * Caller field length MUST be 256 bytes (same as LK-TEXT).      *
      *----------------------------------------------------------------*
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. RM-COBOL.
       OBJECT-COMPUTER. RM-COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Loop index for scanning the field one byte at a time
       01  WS-I                  PIC 9(4) VALUE ZERO.
      * Current character under test
       01  WS-CHAR               PIC X    VALUE SPACE.
      * Fixed length of the linkage text field
       01  WS-FIELD-LEN          PIC 9(4) VALUE 256.

       LINKAGE SECTION.
      * Text to validate (caller passes working-storage field)
       01  LK-TEXT.
           05  LK-CHAR OCCURS 256 TIMES PIC X.
      * "Y" = all characters keyboard-legal; "N" = invalid found
       01  LK-VALID-FLAG         PIC X.
      * 1-based position of first bad character; ZERO if valid
       01  LK-BAD-POS            PIC 9(4).

       PROCEDURE DIVISION USING LK-TEXT
                                LK-VALID-FLAG
                                LK-BAD-POS.
       A000-MAIN.
      * Assume valid until a bad character is found
           MOVE "Y" TO LK-VALID-FLAG.
           MOVE ZERO TO LK-BAD-POS.
           MOVE ZERO TO WS-I.

      * Scan every byte; stop early when first invalid is found
           PERFORM VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > WS-FIELD-LEN
                  OR LK-VALID-FLAG = "N"
               MOVE LK-CHAR (WS-I) TO WS-CHAR
      * Below SPACE = controls (incl. Tab/CR/LF); above "~" = non-ASCII
               IF WS-CHAR < SPACE
               OR WS-CHAR > "~"
                   MOVE "N" TO LK-VALID-FLAG
                   MOVE WS-I TO LK-BAD-POS
               END-IF
           END-PERFORM.

           EXIT PROGRAM.
