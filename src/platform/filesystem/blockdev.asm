[BITS 64]
DEFAULT REL

%include "platform/blockdev.inc"

global blk_register
global blk_get
global blk_count
global blk_read

section .bss
align 8
blk_table:      resq MAX_BLOCKDEVS
blk_num:        resd 1

section .text

; ===============================================================
; blk_register
; IN : RDI = blockdev_t* must stayvalid forever)
; OUT : EAX = index, or -1 if the table is full
; ===============================================================
blk_register:
    mov eax, dword [rel blk_num]
    cmp eax, MAX_BLOCKDEVS
    jae .full
    lea rdx, [rel blk_table]
    mov qword [rdx + rax * 8], rdi
    inc dword [rel blk_num]
    ret
.full:
    mov eax, -1
    ret


; ==============================================================
; blk_get
; IN : EDI = index
; OUT : RAX = blockdev_t*, or 0 if the index doesn't exist
; ==============================================================
blk_get:
    xor eax, eax
    cmp edi, dword [rel blk_num]
    jae .done
    lea rdx, [rel blk_table]
    mov eax, edi
    mov rax, qword [rdx + rax * 8]
.done:
    ret


; ==============================================================
; blk_count
; OUT : EAX = number of registered devices
; ==============================================================
blk_count:
    mov eax, dword [rel blk_num]
    ret

; ==============================================================
; blk_read : thin dispatcher (tail call to the backend)
; IN :
;       RDI = blockdev_t*
;       RSI = lba
;       RDX = count
;       RCX = buf
; OUT :
;       RAX = 1 ok / 0 error
; ==============================================================
blk_read:
    jmp qword [rdi + blockdev_t.read]