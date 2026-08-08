; M2 — Gopalan lab manual (MASM 16-bit), Experiment 4.1: "WRITE AN
; ALP TO FIND THE LARGEST NUMBER FROM THE GIVEN ARRAY".
;
; Adapted from `.MODEL SMALL/.STACK 100/.DATA/.CODE` to a self
; contained .com: data sits in the code segment behind a `jmp start`
; and `MOV AX,@DATA` is dropped. Every instruction body is verbatim.
;
; Manual's own expected output: SMALL = 76h (the array's largest
; element). The array in the manual is 12h, 37h, 01h, 36h, 76h.

org 100h
    jmp start

nums  db 12h, 37h, 01h, 36h, 76h   ; initialize data
small db 00h                       ; to store largest number

start:
    mov cl, 05h          ; set counter
    mov al, 00h
    lea si, nums        ; pointer to number
loop1:
    cmp al, [si]        ; compare 1st and 2nd
    jnc loop2
    mov al, [si]
loop2:
    inc si
    dec cl
    jnz loop1
    mov small, al
    mov ah, 4ch
    int 21h