; M2 — Gopalan lab manual (MASM 16-bit), Experiment 8.2: "PROGRAM FOR
; SEVEN SEGMENT LED DISPLAY THROUGH 8255 (PCI BASED)".
;
; Adapted from `.MODEL SMALL/.DATA/.CODE` to a self-contained .com.
; Two deltas, both documented-documented:
;   * data moved into the code segment after `jmp start`;
;   * the DELAY loop (BX=0FFh   CX=0FFFh per call) shortened so the
;     corpus run stays comfortably inside the step cap — timing is
;     not part of the asserted contract.
; Everything else is verbatim: control 80h to the control register,
; six digit-writes per DISPLAY pass alternating FIRE ("1:178006") and
; HELP digits, 50 passes each, looped twice with DI, and LODSB-driven
; data.

org 100h
    jmp start

porta equ 0d400h         ; port a : output port
portc equ 0d402h         ; port c : output port
cr    equ 0d403h

fire  db 79h, 77h, 06h, 71h, 00h, 00h   ; segment codes
help  db 00h, 00h, 73h, 38h, 79h, 76h

start:
    mov al, 80h
    mov dx, cr
    out dx, al
    mov cx, 02h
again:
    mov di, 50
disp1:
    lea si, fire
    call display
    dec di
    jnz disp1
    mov di, 50
disp2:
    lea si, help
    call display
    dec di
    jnz disp2
    loop again
    mov ah, 4ch
    int 21h

display:
    mov ah, 0
backd:
    mov al, ah
    mov dx, portc
    out dx, al
    lodsb
    mov dx, porta
    out dx, al
    call delay
    inc ah
    cmp ah, 6
    jne backd
    ret

delay:                      ; manual: BX=0FFh, CX=0FFFh, PUSH/POP'd —
                            ; shortened loop counts, same structure
    push bx
    push cx
    mov bx, 01h
l2:
    mov cx, 20h
l1:
    loop l1
    dec bx
    jnz l2
    pop cx
    pop bx
    ret