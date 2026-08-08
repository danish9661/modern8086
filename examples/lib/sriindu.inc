; sriindu.inc — M3 Sri Indu 8255 port names (GAP-403).
;
; PR 8 (Option A) already aliases this word-slot map at the emulator
; level, so the manual's source runs unchanged without this file:
;
;   PA 0FFC0H -> 7-segment (legacy port 199)
;   PB 0FFC2H -> stepper coils (legacy port 7)
;   PC 0FFC4H -> LED-matrix row (legacy port 10)
;   CR 0FFC6H -> control register (mode-0 direction bits)
;
; Note the 2-byte pitch: the kit decodes the 8255 on word-slot
; addresses, so the control register lives at base + 6, not + 3.
;
; Use this include instead of a hand-written EQU block when the manual
; listing wires the PPI addresses differently — then substitute the
; matching legacy port symbol from lib/lab_ports.inc.
;
; INCLUDE rule of thumb: ORG 100h, then INCLUDE, then code.

PORTA EQU 0FFC0h
PORTB EQU 0FFC2h
PORTC EQU 0FFC4h
CTRL  EQU 0FFC6h