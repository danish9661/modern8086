; M4 — BMS Institute of Technology (Shankar), "15CSL48 Microprocessor
; Lab Manual — Software Part", Program 1: binary search for a 16-bit
; key in a sorted 16-bit array.
;
; Adapted from `.MODEL SMALL` full-segment form to a .com:
;   * `initds` macro (MOV AX,@DATA) dropped — data lives in the same
;     segment in the .com form;
;   * `len dw ($-array)/2` — label-difference expressions are not yet
;     supported (GAP-502); explicit `len dw 5` (5 words) instead;
;   * `cmp cx, array[si]` — the `label[reg]` address notation is not
;     yet supported (GAP-501); equivalent LEA/ADD/SI-indexed form.
; The printf/putchar/exit macros are transcribed verbatim (expanded
; only where the dialect demands; the assembler's macro support
; handles them, but keeping the expansions makes the corpus's
; expected output independent of macro machinery).
;
; Manual expectation: prints "Element found at position : 2" and
; exits; a leftover AL = '2' (0x32) yields exit status 50.

org 100h
    jmp start

array   dw 1122h, 2345h, 3333h, 4455h, 6666h   ; 16-bit list
len     dw 5
foundmsg db 'Element found at position : $'
notmsg  db 'Element not found $'
position db 0

start:
    mov bx, 1          ; low
    mov dx, len        ; high
    mov cx, 2345h      ; key
again:
    cmp bx, dx         ; while (low <= high)
    ja failure
    mov ax, bx
    add ax, dx         ; low + high
    shr ax, 1          ; (low + high) / 2
    mov si, ax
    dec si             ; adjust the index (pointing to mid)
    add si, si         ; for 16 bit data
    lea di, array
    add di, si
    cmp cx, [di]       ; if (key == array[mid])
    jae bigger
    dec ax             ; dec high (search left half)
    mov dx, ax
    jmp again
bigger:
    je success         ; found case
    inc ax             ; inc low
    mov bx, ax
    jmp again
success:
    add al, 30h        ; to ascii
    mov position, al
    mov ah, 9
    lea dx, foundmsg
    int 21h
    mov dl, position
    mov ah, 2
    int 21h
    mov ah, 4ch
    int 21h
failure:
    mov ah, 9
    lea dx, notmsg
    int 21h
    mov ah, 4ch
    int 21h