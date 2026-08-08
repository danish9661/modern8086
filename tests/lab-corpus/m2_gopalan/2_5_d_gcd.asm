; M2 — Gopalan College lab manual (MASM 8086/8088 16-bit experiments),
; Experiment 2.5.D: "WRITE AN ALP TO FIND THE GCD OF TWO 16-BIT
; UNSIGNED NUMBERS".
;
; Adapted from `.MODEL SMALL/.DATA/.CODE` full-segment form (unsupported,
; GAP-013) to a self-contained .com: the data table moved into the code
; segment after a `jmp start`; `MOV AX,@DATA/MOV DS,AX` dropped. Every
; instruction after that is verbatim.
;
; gcd(5, 15) = 5, stored at GCD.

org 100h
    jmp start

num1 dw 0005h
num2 dw 000fh
gcd  dw 0000h

start:
    mov ax, num1        ; load the first number
    mov bx, num2        ; load the second number
again:
    cmp ax, bx          ; are they equal?
    je exit             ; yes, save the gcd
    jb exch             ; no: if ax < bx, exchange the numbers
back:
    mov dx, 0000h
    div bx              ; check whether ax is divisible by bx
    cmp dx, 0000h       ; is there a remainder?
    je exit             ; no, save gcd
    mov ax, dx          ; move the remainder as num1 data
    jmp again           ; repeat until there is no remainder
exch:
    xchg ax, bx         ; load the higher number in ax and
    jmp back            ; the lower one in bx, then continue
exit:
    mov gcd, bx         ; save the gcd
    mov ah, 4ch
    int 21h