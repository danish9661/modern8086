; gopalan.inc — M2 Gopalan 10ECL68 8255 port names (GAP-402).
;
; PR 8 (Option A) already aliases both kit variants at the emulator
; level, so the manual's source runs unchanged without this file:
;
;   Kit 1: PORTA 0D400H -> 7-segment (legacy port 199)
;          PORTB 0D401H -> stepper coils (legacy port 7)
;          PORTC 0D402H -> LED-matrix row (legacy port 10)
;          CTRL  0D403H -> control register (mode-0 direction bits)
;   Kit 2: 0E800H .. 0E803H wired identically.
;
; The 8255 control register is honoured: writes to an input-mode port
; are ignored, reads from an input-mode port return the pin byte
; (always 0 — no switch hardware), and reads from an output-mode port
; return the output latch.
;
; Use this include instead of a hand-written EQU block when the manual
; listing wires the PPI addresses differently (an "unusual layout",
; e.g. 8.3's PB/PC) — then substitute the matching legacy port symbol
; from lib/lab_ports.inc.
;
; INCLUDE rule of thumb: ORG 100h, then INCLUDE, then code.

PORTA       EQU 0D400h
PORTB       EQU 0D401h
PORTC       EQU 0D402h
CTRL        EQU 0D403h

KITB_PORTA  EQU 0E800h
KITB_PORTB  EQU 0E801h
KITB_PORTC  EQU 0E802h
KITB_CTRL   EQU 0E803h