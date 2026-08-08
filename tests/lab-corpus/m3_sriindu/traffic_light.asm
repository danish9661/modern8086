; M3 — Sri Indu College of Engineering & Technology, "Microprocessors
; and Microcontrollers Lab File" (2022-07), Program: "TRAFFIC LIGHT
; SIMULATOR interface" — the 8255 program cited in the audit (ports
; around 0FFC0H..0FFC6H, GAP-403).
;
; The original is full-segment (`CODE SEGMENT`... `ORG 0000:4000H`)
; plus a trailing `JMP TOP` that loops the traffic sequence forever.
; Adaptations (documented):
;   * wrapped as a .com: SEGMENT/ASSUME/ENDS forms dropped, ORG 100h;
;   * the infinite `JMP TOP` replaced by exit INT 4C after one full
;     loop so the runner sees a halt;
;   * DELAY (BX=10h x CX=0FFFFh) shortened — timing is not asserted.
; Instruction bodies and the port/order sequence are verbatim.

org 100h
    jmp start

cwr   equ 0ffc6h
porta equ 0ffc0h
portb equ 0ffc2h
portc equ 0ffc4h

start:
    mov al, 80h
    mov dx, cwr
    out dx, al
    mov al, 0f3h
    mov dx, portc
    out dx, al
    mov al, 0ffh
    mov dx, porta
    out dx, al
    mov dx, portb
    out dx, al
    mov cl, 03h
    call delay

top:
    mov al, 0eeh
    mov dx, porta
    out dx, al
    mov al, 0eeh
    mov dx, portb
    out dx, al
    mov cl, 02h
    call delay

    mov al, 0fch
    mov dx, portc
    out dx, al
    mov al, 7dh
    mov dx, porta
    out dx, al
    mov al, 57h
    mov dx, portb
    out dx, al
    mov cl, 15h
    call delay

    mov al, 0e7h
    mov dx, portb
    out dx, al
    mov al, 0fdh
    mov dx, porta
    out dx, al
    mov al, 0edh
    mov dx, porta
    out dx, al
    mov cl, 02h
    call delay

    mov al, 0f7h
    mov dx, portb
    out dx, al
    mov al, 0f0h
    mov dx, portc
    out dx, al
    mov al, 0f1h
    mov dx, porta
    out dx, al
    mov cl, 15h
    call delay

    mov al, 0fbh
    mov dx, porta
    out dx, al
    mov dx, portb
    out dx, al
    mov al, 50h
    mov dx, portc
    out dx, al
    mov cl, 15h
    call delay

    mov al, 0feh
    mov dx, porta
    out dx, al
    mov dx, portb
    out dx, al
    mov cl, 03
    call delay

    mov al, 0ffh
    mov dx, porta
    out dx, al
    mov al, 0afh
    mov dx, portc
    out dx, al
    mov al, 0eeh
    mov dx, porta
    out dx, al
    mov dx, portb
    out dx, al
    mov cl, 02
    call delay

    mov al, 0bfh
    mov dx, porta
    out dx, al
    mov dx, portb
    out dx, al
    mov cl, 15h
    call delay

    ; manual: JMP TOP (run forever) — halting after one cycle
    mov ah, 4ch
    int 21h

delay:
    mov bx, 1h
d1:
    mov cx, 0ffh
d2:
    loop d2
    dec bx
    jnz d1
    ret