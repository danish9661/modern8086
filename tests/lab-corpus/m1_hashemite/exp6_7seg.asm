; M1 — Hashemite University, "Microprocessor Lab Manual MTS-8088",
; Experiment 6: "I/O Applications: 7 Segment" (p. 47).
;
; VERBATIM apart from two structural deltas:
;   * `.MODEL SMALL` / `.CODE` wrappers dropped (full-segment form is
;     PR 4; the .com form below is instruction-identical).
;   * The manual's `JMP FINISH` (a deliberate hanging loop) is replaced
;     by a standard INT 21h exit so the runner observes a halt. The
;     display sequence written to the 8255 is unchanged.
;
; Gasán-cause: control word 80h = all-output mode 0 on the 8255,
; then the digit sequence 1..9 is written to port A. On exit, AL
; still holds 10 (the loop terminator), so the asserted exit code
; is 10 — the manual never exits, and no register is reset for it.

org 100h

    mov dx, 0ff13h      ; 8255 control register (M1 base 0FF10h + 3)
    mov al, 80h
    out dx, al          ; all ports output, mode select
    mov dx, 0ff10h      ; port A — 7-segment data
    mov al, 1
DISPLAY:
    out dx, al
    call DELAY
    inc al
    cmp al, 10
    jne DISPLAY
    ; (manual: JMP FINISH to loop forever; halting instead)
    mov ah, 4ch
    int 21h

DELAY:
    mov cx, 0ffffh
L1:
    loop L1
    ret