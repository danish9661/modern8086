; M4 — BMS Institute of Technology (Shankar), "15CSL48 Microprocessor
; Lab Manual — Software Part", Program 4: nCr using a recursive
; procedure. n = 6, r = 3, expectation: 6C3 = 20.
;
; Adapted from `.MODEL SMALL` to a .com: `initds` dropped (data and
; code share the segment); putchar macro expanded inline; the
; `add answer, imm/reg` forms use bracketed memory (`add [answer], al`)
; because the bare-label arithmetic-operand form is not yet supported
; (GAP-503). The ncr procedure is otherwise verbatim (the manual's
; recurrence: nCr = n-1Cr + n-1Cr-1).
;
; Expected stdout: "20".

org 100h
    jmp start

n      db 6                ; 6C3
r      db 3
answer db 0

start:
    mov al, n
    mov bl, r
    call ncr               ; compute 6C3
    mov al, answer
    aam                    ; split into al & ah
    add ax, 3030h          ; convert to ascii
    mov bx, ax
    mov dl, bh             ; putchar bh: first digit
    mov ah, 2
    int 21h
    mov dl, bl             ; putchar bl: second digit
    mov ah, 2
    int 21h
    mov ah, 4ch
    int 21h

ncr:
    cmp bl, 0              ;   nC0  = 1
    jne go1
    add byte ptr [answer], 1
    ret
go1:
    cmp bl, al             ;   nCn  = 1
    jne go2
    add byte ptr [answer], 1
    ret
go2:
    cmp bl, 1              ;   nC1  = n
    jne go3
    add [answer], al
    ret
go3:
    dec al                 ;   n-1Cn-1 = n-1? (book tail: n-1 Cn-1)
    cmp bl, al
    jne go4
    inc al
    add [answer], al
    ret
go4:
    push ax
    push bx
    call ncr               ;   n-1 Cr
    pop bx
    pop ax
    dec bx
    push ax
    push bx
    call ncr               ;   n-1 Cr-1
    pop bx
    pop ax
    ret