; mts8088.inc — M1 Hashemite MTS-8088 trainer 8255 port names (GAP-401).
;
; PR 8 (Option A) already aliases these exact addresses at the emulator
; level, so the manual's source runs unchanged without this file:
;
;   PA 0FF10H → 7-segment (legacy port 199)
;   PB 0FF11H → stepper coils (legacy port 7)
;   PC 0FF12H → LED-matrix row (legacy port 10)
;   CR 0FF13H → control register (mode-0 direction bits honoured)
;
; Use this include instead of a hand-written EQU block when the manual
; listing already wires the PPI addresses differently (an "unusual
; layout", e.g. Experiment 7's dot-matrix drives PA on the LED data
; bus) — then substitute the corresponding legacy port symbol from
; lib/lab_ports.inc.
;
; INCLUDE rule of thumb: ORG 100h, then INCLUDE, then code.

PORTA EQU 0FF10h
PORTB EQU 0FF11h
PORTC EQU 0FF12h
CTRL  EQU 0FF13h