[BITS 64]
DEFAULT REL

%include "platform/blockdev.inc"
%include "platform/serial.inc"

global atapi_register

extern detect_cdrom         ; atapi.asm : rax = 1, if a drive answered
extern read_cdrom_sector    ; atapi.asm : rdi = lba, rsi = buf
extern blk_register

section .data
align 8
atapi_bdev:
    istruc blockdev_t
        at blockdev_t.read,         dq atapi_blk_read
        at blockdev_t.block_size,   dd 2048
        at blockdev_t.num_blocks,   dq 0
        at blockdev_t.priv,         dq 0
    iend

section .text

; ============================================================
; atapi_register
; probes the drive and, if there is one, registers it as a blockdev.
; OUT : RAX = 1 registered / 0 no drive
; ============================================================
atapi_register:
    call detect_cdrom
    test rax, rax
    jz .none
    lea rdi, [rel atapi_bdev]
    call blk_register
    mov eax, 1
    ret
.none:
    PRINT_INLINE "[ATAPI] No drive found"
    xor eax, eax
    ret

; =============================================================
; atapi_blk_read : blockdev_t.read implementation
; IN :
;       RDI = blockdev_t*
;       RSI = lba
;       RDX = count
;       RCX = buf
; OUT :
;       RAX = 1 ok / 0 error
; =============================================================
atapi_blk_read:
    push rbx
    push r12
    push r13
    mov rbx, rsi        ; lba
    mov r12, rdx        ; count
    mov r13, rcx        ; buf
.loop:
    test r12, r12
    jz .ok
    mov rdi, rbx
    mov rsi, r13
    call read_cdrom_sector
    test rax, rax
    jz .fail
    inc rbx
    add r13, 2048
    dec r12
    jmp .loop
.ok:
    mov eax, 1
    jmp .out
.fail:
    PRINT_INLINE "[ATAPI BLK] sector read failed"
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret