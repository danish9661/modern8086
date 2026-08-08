; M1 — Hashemite University, "Microprocessor Lab Manual MCPM-8088",
; Experiment 7: "I/O Applications: Dynamic Display" (p. 49).
;
; The manual's Example block transcribed VERBATIM (no .MODEL wrapper
; in the original either — it is a bare instruction sequence) plus the
; standard exit the kit's monitor would otherwise supply via its
; command prompt after the last OUT.

org 100h

    mov dx, 0ff12h      ; port C — row select for the LED matrix. On exit AL still holds
; the last datum (FFh), hence the 255 exit code asserted in the json.
    mov al, 10h         ; select row 1 (second row)
    out dx, al
    mov dx, 0ff10h      ; port A — LED data
    mov al, 0ffh        ; all 8 LEDs on
    out dx, al

    mov ah, 4ch
    int 21h