; lab_ports.inc — symbolic names for modern8086's native virtual
; peripherals + per-lab-manual aliasing notes (PR 8, GAP-400..403).
;
; Why this file exists
; --------------------
; The four 8086 lab manuals catalogued in docs/lab-manual-audit.md
; (Hashemite MTS-8088 / Gopalan 10ECL68 / Sri Indu / BMSIT 15CSL48)
; drive their hardware through 8255 PPI chips wired to trainer ports.
; Since PR 8, the emulator does this transparently (Option A): the
; chip is emulated at the manuals' addresses, and output bytes mirror
; onto the legacy virtual peripherals below, so most manual programs
; run as written:
;
;   PA on any kit base -> 7-segment (SEVEN_SEG_PORT)
;   PB on any kit base -> stepper coils (STEPPER_PORT)
;   PC on any kit base -> LED-matrix row select (LED_MATRIX_ROW)
;
; Kit bases: M1 0FF10H..0FF13H | M2 0D400H..0D403H and 0E800H..0E803H
; | M3 0FFC0H/0FFC2H/0FFC4H + control at 0FFC6H. The 8255 control
; register is honoured (mode-0 direction bits): writes to input-mode
; ports are ignored, reads return the pin byte (0 — no switch
; hardware). See include files mts8088.inc / gopalan.inc /
; sriindu.inc for the per-manual names.
;
; An experiment wired to a DIFFERENT peripheral than the default
; routes above ("unusual layout", e.g. M1 Experiment 7's dot-matrix
; drives PA on the LED data bus) can substitute the matching native
; symbol below.
;
; Native peripherals on modern8086
; ------------------------------------
SEVEN_SEG_PORT      EQU 199         ; 7-segment display, 1 byte = pattern
TRAFFIC_LIGHT_PORT  EQU 4           ; traffic-light controller
LED_MATRIX_DATA     EQU 9           ; 8x8 LED matrix, row pixel data
LED_MATRIX_ROW      EQU 10          ; 8x8 LED matrix, row address (0..7)
STEPPER_PORT        EQU 7           ; stepper-motor coil bits
PRINTER_PORT        EQU 0378h       ; LPT1-style printer
ROBOT_PORT          EQU 12          ; robot command port (0..4)

; Per-experiment port mapping cheat-sheet
; ---------------------------------------
;   Manual / experiment       | Manual symbol | Runs as (emulator alias)
;   --------------------------+---------------+----------------------
;   M1 Exp 6 (7-seg sequence) | PA = 0FF10H   | SEVEN_SEG_PORT
;   M1 Exp 7 (dot-matrix)     | PC = 0FF12H   | LED_MATRIX_ROW
;                             | PA = 0FF10H   | (unusual — see below)
;   M1 Exp 8 (stepper)        | PA = 0FF10H   | (unusual — see below)
;   M2 8.1 (matrix keyboard)  | PA = 0D400H   | reads 0 (no switches)
;   M2 8.2 (7-seg via 8255)   | PA = 0D400H   | SEVEN_SEG_PORT
;   M2 8.3 (LED readback)     | PA = 0D400H   | SEVEN_SEG_PORT
;   M3 PPI program            | PA = 0FFC0H   | SEVEN_SEG_PORT
;
; For a non-default wiring point the instruction's DESTINATION at the
; right native bus, e.g. the M1 Experiment 7 dot-matrix driver:
;   row select byte  -> LED_MATRIX_ROW   (port 10)
;   row pixel data   -> LED_MATRIX_DATA  (port 9)