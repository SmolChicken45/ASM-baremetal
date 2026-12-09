[BITS 64]
DEFAULT REL

%define CON_SCALE   2
%define CON_BPP     4
%define CON_FG      0x00FFFFFF
%define CON_BG      0x00000000
%define CELL        (8 * CON_SCALE)

extern SCR_address
extern SCR_width
extern SCR_height
extern SCR_pitch

global console_init
global console_putc
global console_write_string
global console_write_rax_hex
global console_enabled

section .data
console_enabled:        db 1

section .bss
alignb 4
con_x:                  resd 1      ; cursor in pixels
con_y:                  resd 1
con_utf8:               resb 1      ; previous byte was 0xC3

section .rodata
extern font8x8

; UTF-8 "C3 xx" (U+00C0..U+00FF) -> closest ASCII letter, index = xx - 0x80
utf8_c3_map:
    db "AAAAAAACEEEEIIII"           ; C0..CF
    db "DNOOOOOxOUUUUYPs"           ; D0..DF
    db "aaaaaaaceeeeiiii"           ; E0..EF
    db "dnooooo/ouuuuypy"           ; F0..FF

section .text

; console_init : clears the whole screen, cursor to top-left
console_init:
    push rax
    push rcx
    push rdx
    push rdi
    mov dword [rel con_x], 0
    mov dword [rel con_y], 0
    mov byte [rel con_utf8], 0
    mov rdi, [rel SCR_address]
    test rdi, rdi
    jz .out
    mov edx, dword [rel SCR_height]
    call con_clear_rows
.out:
    pop rdi
    pop rdx
    pop rcx
    pop rax
    ret

; rdi = first pixel row address, edx = row count
con_clear_rows:
    cld
.row:
    push rdi
    mov ecx, dword [rel SCR_width]
    mov eax, CON_BG
    rep stosd
    pop rdi
    mov eax, dword [rel SCR_pitch]
    add rdi, rax
    dec edx
    jnz .row
    ret

con_newline:
    mov dword [rel con_x], 0
    mov eax, dword [rel con_y]
    add eax, CELL
    mov ecx, eax
    add ecx, CELL
    cmp ecx, dword [rel SCR_height]
    jbe .store
    xor eax, eax        ; wrap to the top
.store:
    mov dword [rel con_y], eax
    mov ecx, dword [rel SCR_pitch]
    imul rax, rcx
    add rax, [rel SCR_address]
    mov rdi, rax
    mov edx, CELL
    jmp con_clear_rows  ; tail call


; AL = byte ASCII or UTF-8
console_putc:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    push r8
    push r9
    push r10
    push r11
    pushfq

    cmp byte [rel console_enabled], 0
    je .out
    cmp qword [rel SCR_address], 0
    je .out

    movzx r8d, al
    cmp r8d, 0x80
    jb .ascii
    cmp r8d, 0xC0
    jb .cont

    ; --- UTF-8 lead byte
    cmp r8d, 0xC3
    sete byte [rel con_utf8]
    je .out
    mov r8d, '?'
    jmp .printable

.cont:
    cmp byte [rel con_utf8], 0
    je .out     ;belongs to a char we already replaced
    mov byte [rel con_utf8], 0
    lea rbx, [rel utf8_c3_map]
    movzx r8d, byte [rbx + r8 - 0x80]
    jmp .printable

.ascii:
    mov byte [rel con_utf8], 0
    cmp r8d, 13
    je .cr
    cmp r8d, 10
    je .lf
    cmp r8d, 9
    jne .chk
    mov r8d, ' '    ; tab -> space
.chk:
    cmp r8d, 32
    jb .out     ; other control chars ignore

.printable:
    and r8d, 0x7F
    ; wrap at right edge
    mov eax, dword [rel con_x]
    add eax, CELL
    cmp eax, dword [rel SCR_width]
    jbe .draw
    call con_newline

.draw:
    lea rsi, [rel font8x8]
    lea rsi, [rsi + r8 * 8]     ; rsi -> 8 glyph rows

    mov eax, dword [rel con_y]
    mov ecx, dword [rel SCR_pitch]
    imul rax, rcx
    mov ecx, dword [rel con_x]
    imul rcx, rcx, CON_BPP
    add rax, rcx
    add rax, [rel SCR_address]
    mov rdi, rax        ; rdi -> top-left pixel of the cell

    mov r9d, 8
.grow:
    movzx ebx, byte [rsi]
    mov r10d, CON_SCALE ; vertical repeat
.vrep:
    mov rdx, rdi
    mov ecx, 8          ; glyph columns
    mov eax, ebx
.gcol:
    mov r11d, CON_BG
    test eax, 1     ; bit 0 leftmost pixel
    jz .px
    mov r11d, CON_FG
.px:
%rep CON_SCALE
    mov dword [rdx], r11d
    add rdx, CON_BPP
%endrep
    shr eax, 1
    dec ecx
    jnz .gcol
    mov eax, dword [rel SCR_pitch]
    add rdi, rax
    dec r10d
    jnz .vrep
    inc rsi
    dec r9d
    jnz .grow

    add dword [rel con_x], CELL
    jmp .out

.cr:
    mov dword [rel con_x], 0
    jmp .out

.lf:
    call con_newline

.out:
    popfq
    pop r11
    pop r10
    pop r9
    pop r8
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret


console_write_string:
    push rax
    push rcx
    push rsi
    mov rsi, rax
    test rcx, rcx
    jz .done
.loop:
    mov al, byte [rsi]
    call console_putc
    inc rsi
    dec rcx
    jnz .loop
.done:
    pop rsi
    pop rcx
    pop rax
    ret

console_write_rax_hex:
    push rax
    push rcx
    push rdx
    mov rdx, rax
    mov al, '0'
    call console_putc
    mov al, 'x'
    call console_putc
    mov ecx, 16
.digits:
    rol rdx, 4
    mov eax, edx
    and eax, 0x0F
    add al, '0'
    cmp al, '9'
    jbe .emit
    add al, 7
.emit:
    call console_putc
    dec ecx
    jnz .digits
    mov al, 13
    call console_putc
    mov al, 10
    call console_putc
    pop rdx
    pop rcx
    pop rax
    ret
