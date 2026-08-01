# RM-COBOL Keyboard Character Validator — Work History

**Project folder:** `/home/crduser/Downloads/26.RM-COBOL`  
**Date:** 2026-08-01  
**Budget (client project):** $140.00 USD  

---

## 1. Client request (summary)

Client needed a small, self-contained **RM-COBOL** procedure that can be `CALL`ed from existing programs to verify a text field contains only characters that appear on a standard keyboard.

### Requirements

| Item | Detail |
|------|--------|
| Dialect | RM-COBOL / classic COBOL 85 (no `FUNCTION` verbs, no mainframe-only syntax) |
| Input | One alphanumeric field already in working-storage |
| Output | Valid/invalid indicator + first offending character position |
| Deliverables | Callable routine + small driver showing the `CALL` + brief inline comments |
| Testing intent | Load records from proprietary COBOL DB; only keyboard-legal strings pass |

### Clarifications from chat

- **No** Tab, **no** LF, **no** CR  
- Valid = everything on a normal keyboard: letters, digits, punctuation/symbols (`%`, `^`, `&`, etc.)  
- Interpreted as **standard ASCII printable range 32–126** (space through tilde)  
- Extended/high-bit ASCII is **not** valid  

---

## 2. Chat timeline (client ↔ developer)

1. Client described need: detect junk / control / non-keyboard characters in a file/field.  
2. Developer proposed RM-COBOL 85-compatible scan returning flag + first invalid position + driver.  
3. Client confirmed: just need the code; large project elsewhere; little time to write it.  
4. Bid awarded; milestone **$140.00 USD** created.  
5. Final rules locked: ASCII keyboard chars OK; **no Tab / LF / CR**.  
6. Work started and delivered in this workspace.

---

## 3. What was built

### Files

| File | Role |
|------|------|
| `CHKKEYBD.CBL` | Callable validator program |
| `DRVKEYBD.CBL` | Sample driver with four tests |

### CALL interface

```cobol
CALL "CHKKEYBD" USING WS-YOUR-FIELD
                      WS-VALID-FLAG
                      WS-BAD-POS
```

| Parameter | Picture | Meaning |
|-----------|---------|---------|
| Text field | `PIC X(256)` | Text to scan (SPACE-fill unused bytes) |
| Valid flag | `PIC X` | `"Y"` = valid, `"N"` = invalid |
| Bad position | `PIC 9(4)` | 1-based first bad position, or `0` if valid |

### Validation rule

- **Valid:** character `>= SPACE` and `<= "~"` (ASCII 32–126)  
- **Invalid:** anything below space (controls including Tab/CR/LF) or above tilde (DEL / extended bytes)

Implementation uses a simple byte loop over `OCCURS 256` — no `FUNCTION` verbs.

---

## 4. Driver test cases

| Test | Data | Expected |
|------|------|----------|
| 1 | Printable ASCII sample | `FLAG=Y` `POS=0000` |
| 2 | Embedded Tab `X"09"` at position 5 | `FLAG=N` `POS=0005` |
| 3 | CR `X"0D"` then LF `X"0A"` | `FLAG=N` `POS=0005` |
| 4 | Extended byte `X"A3"` at position 6 | `FLAG=N` `POS=0006` |

### Build / run (RM-COBOL)

```bash
rmcobol CHKKEYBD.CBL
rmcobol DRVKEYBD.CBL
runcobol DRVKEYBD
```

---

## 5. Review notes (deep check)

### No blocking code defects after cleanup

Statement-ending periods were added for safer RM-COBOL compiles; CALL contract documented in `CHKKEYBD` header.

### Usage constraints (not bugs)

1. Caller field length **must be 256** (match `OCCURS` / `WS-FIELD-LEN`).  
2. **SPACE-fill** unused bytes before `CALL`, or leftover LOW-VALUES/junk can false-fail.  
3. Runtime compile/test must be done on the client’s RM-COBOL environment.

### Where to use

- After DB read / before write or export  
- File import / interface loads  
- Screen input checks  
- Batch scan/cleanup jobs  

---

## 6. Work classification

Small **legacy COBOL utility / data-quality validation** task — a drop-in character check helper for an existing RM-COBOL system, not a full application or modernization project.

---

## 7. Status

**Done.** Deliverables are in the project folder and ready for the client to compile, run the driver, then wire `CHKKEYBD` into their programs.

If the real DB field size is not 256, resize together:

- `WS-FIELD-LEN`  
- `LK-CHAR OCCURS n`  
- caller `PIC X(n)` / driver `WS-TEST-TEXT`
