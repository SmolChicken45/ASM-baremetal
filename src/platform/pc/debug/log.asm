[BITS 64]
DEFAULT REL

extern serial_write_string
extern serial_write_rax_hex
extern console_write_string
extern console_write_rax_hex

global log_write_string
global log_write_rax_hex

section .text

; RAX = pointer, RCX = length
log_write_string:
    push rax
    push rcx
    call serial_write_string
    pop rcx
    pop rax
    jmp console_write_string    ; preserves everythin tail call


log_write_rax_hex:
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
    push rax
    call serial_write_rax_hex
    pop rax
    call console_write_rax_hex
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
