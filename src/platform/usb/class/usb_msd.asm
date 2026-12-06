[BITS 64]
DEFAULT REL


%include "platform/serial.inc"
%include "platform/memory.inc"
%include "platform/xhci.inc"
%include "platform/blockdev.inc"


global msd_ops
global msd_service

extern hcd_tr_enqueue
extern doorbell_base
extern blk_register
extern op_base

section .rodata

msd_ops:
    istruc usb_class_ops
        at usb_class_ops.match,     dq msd_match
        at usb_class_ops.probe,     dq msd_probe
        at usb_class_ops.on_transfer, dq msd_on_transfer
        at usb_class_ops.on_error,  dq msd_on_error
        at usb_class_ops.remove,    dq msd_remove
    iend

section .bss
alignb 65536
msd_dma_area:       resb MSD_MAX_DEVS * MSD_DMA_STRIDE
alignb 8
msd_pool:           resb MSD_MAX_DEVS * msd_dev_t_size

section .text
; IN RDI = usb_interface_t*
; OUT RAX = 1 / 0
msd_match:
    cmp byte [rdi + usb_interface_t.class], USB_CLASS_MASS_STORAGE
    jne .no
    cmp byte [rdi + usb_interface_t.protocol], MSD_PROTO_BOT
    jne .no
    movzx eax, byte [rdi + usb_interface_t.subclass]
    cmp al, MSD_SUBCLASS_SCSI
    je .yes
    cmp al, MSD_SUBCLASS_MMC
    jne .no
.yes:
    mov eax, 1
    ret
.no:
    xor eax, eax
    ret
; IN : RDI = usb_device_t*, RSI = usb_interface_t*
msd_probe:
    push rbx
    push r12
    push r13
    push r14

    mov r12, rdi
    mov r13, rsi

    lea rbx, [rel msd_pool]
    xor r14d, r14d
.find_slot:
    cmp r14d, MSD_MAX_DEVS
    jae .no_slot
    cmp dword [rbx + msd_dev_t.life], MSD_LIFE_FREE
    je .have_slot
    add rbx, msd_dev_t_size
    inc r14d
    jmp .find_slot

.have_slot:
    ; This slot's DMA area
    mov eax, r14d
    imul eax, MSD_DMA_STRIDE
    lea rdx, [rel msd_dma_area]
    add rdx, rax
    mov qword [rbx + msd_dev_t.dma], rdx
    mov qword [rbx + msd_dev_t.ep_in], 0
    mov qword [rbx + msd_dev_t.ep_out], 0

    ; find the Buk IN and Bulk OUT endpoints
    xor r14d, r14d
.ep_loop:
    cmp r14d, MAX_EPS_PER_IFACE
    jae .eps_done
    mov rax, qword [r13 + usb_interface_t.endpoints + r14 * 8]
    test rax, rax
    jz .ep_next
    mov dl, byte [rax + usb_endpoint_t.attributes]
    and dl, 0x03
    cmp dl, 2           ; Bulk
    jne .ep_next
    test byte [rax + usb_endpoint_t.address], 0x80
    jnz .ep_is_in
    mov qword [rbx + msd_dev_t.ep_out], rax
    jmp .ep_next
.ep_is_in:
    mov qword [rbx + msd_dev_t.ep_in], rax
.ep_next:
    inc r14d
    jmp .ep_loop

.eps_done:
    cmp qword [rbx + msd_dev_t.ep_in], 0
    je .no_eps
    cmp qword [rbx + msd_dev_t.ep_out], 0
    je .no_eps

    mov qword [rbx + msd_dev_t.dev], r12
    mov qword [rbx + msd_dev_t.iface], r13
    mov dword [rbx + msd_dev_t.wait], 0
    mov dword [rbx + msd_dev_t.pending], 0
    mov dword [rbx + msd_dev_t.result], 0
    mov dword [rbx + msd_dev_t.tag], 0
    mov qword [r13 + usb_interface_t.driver_data], rbx
    mov dword [rbx + msd_dev_t.life], MSD_LIFE_NEW
    PRINT_INLINE "[USB MSD] Device probed, waiting for msd_service"
    jmp .out

.no_slot:
    PRINT_INLINE "[USB MSD] ERROR: no free slot"
    jmp .out
.no_eps:
    PRINT_INLINE "[USB MSD] ERROR: bulk IN/OUT endpoints not found"
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret


; IN RDI = usb_device_t*, RSI = usb_endpoint_t*, RDX = buf, RCX = len
; only counts events; msd_wait / msd_exec do the real work
msd_on_transfer:
    mov rax, qword [rsi + usb_endpoint_t.interface]
    test rax, rax
    jz .out
    mov rax, qword [rax + usb_interface_t.driver_data]
    test rax, rax
    jz .out
    cmp dword [rax + msd_dev_t.wait], 1
    jne .out
    dec dword [rax + msd_dev_t.pending]
    jnz .out
    mov dword [rax + msd_dev_t.wait], 2
.out:
    ret

; IN RID = usb_device_t*, RSI usb_endpoint_t* RDX = completion code
msd_on_error:
    cmp edx, 1
    je msd_on_transfer
    cmp edx, 13
    je msd_on_transfer
    mov rax, qword [rsi + usb_endpoint_t.interface]
    test rax, rax
    jz .out
    mov rax, qword [rax + usb_interface_t.driver_data]
    test rax, rax
    jz .out
    cmp dword [rax + msd_dev_t.wait], 1
    jne .out
    mov dword [rax + msd_dev_t.result], edx
    mov dword [rax + msd_dev_t.wait], 2
.out:
    ret

msd_remove:
    lea rax, [rel msd_pool]
    xor ecx, ecx
.loop:
    cmp ecx, MSD_MAX_DEVS
    jae .done
    cmp dword [rax + msd_dev_t.life], MSD_LIFE_FREE
    je .next
    cmp qword [rax + msd_dev_t.dev], rdi
    jne .next
    cmp dword [rax + msd_dev_t.life], MSD_LIFE_NEW
    je .free
    mov dword [rax + msd_dev_t.life], MSD_LIFE_DEAD
    jmp .next
.free:
    mov dword [rax + msd_dev_t.life], MSD_LIFE_FREE
.next:
    add rax, msd_dev_t_size
    inc ecx
    jmp .loop
.done:
    ret


; call from the main loop
; initializes evert freshly probed device and registers it as a block dev
; out EAX = number of devices registered by this call
; if > 9, it's the moment to call iso_mount_any
msd_service:
    push rbx
    push r12
    push r13
    lea rbx, [rel msd_pool]
    xor r12d, r12d          ; newly registered
    xor r13d, r13d          ; index
.loop:
    cmp r13d, MSD_MAX_DEVS
    jae .done
    cmp dword [rbx + msd_dev_t.life], MSD_LIFE_NEW
    jne .next
    mov rdi, rbx
    call msd_init_device
    add r12d, eax
.next:
    add rbx, msd_dev_t_size
    inc r13d
    jmp .loop

.done:
    mov eax, r12d
    pop r13
    pop r12
    pop rbx
    ret


msd_init_device:
    push rbx
    push r12
    mov rbx, rdi
    mov r12d, MSD_TUR_RETRIES

.tur:            ; Test Unit Ready (opcode 0)
    mov rdi, rbx
    call msd_clear_cdb
    mov rdi, rbx
    mov esi, 6
    xor edx, edx
    call msd_exec
    test eax, eax
    jz .ready
    cmp eax, 2
    je .fail        ; transport error
    ; "not ready" / unit attention: REQUEST SENSE clears it the retry
    mov rdi, rbx
    call msd_clear_cdb
    mov byte [rbx + msd_dev_t.cdb], 0x03
    mov byte [rbx + msd_dev_t.cdb + 4], 18
    mov rdi, rbx
    mov esi, 6
    mov edx, 18
    call msd_exec
    cmp eax, 2
    je .fail
    call msd_delay
    dec r12d
    jnz .tur
    PRINT_INLINE "[USB MSD] Unit never became ready"
    jmp .fail

.ready:         ; READ CAPACITY(10) (opcode 0x25)
    mov rdi, rbx
    call msd_clear_cdb
    mov byte [rbx +msd_dev_t.cdb], 0x25
    mov rdi, rbx
    mov esi, 10
    mov edx, 8
    call msd_exec
    test eax, eax
    jnz .fail

    mov rax, qword [rbx + msd_dev_t.dma]
    mov ecx, dword [rax + MSD_DATA_OFF] ;last LBA big-endian
    bswap ecx
    mov edx, dword [rax + MSD_DATA_OFF + 4] ; block length, big-endian
    bswap edx

    cmp edx, 512
    jb .bad_geometry
    cmp edx, MSD_DATA_SIZE
    ja .bad_geometry
    mov eax, edx
    dec eax
    test eax, edx
    jnz .bad_geometry       ; not a power of 2

    mov dword [rbx + msd_dev_t.block_size], edx
    lea rax, [rcx + 1]      ; ecx is zero extended
    mov qword [rbx + msd_dev_t.num_blocks], rax
    mov ecx, edx
    mov eax, MSD_DATA_SIZE
    xor edx, edx
    div ecx
    mov dword [rbx + msd_dev_t.chunk_blocks], eax

    ; fill and register the blockdev
    lea rdi, [rbx + msd_dev_t.bdev]
    lea rax, [rel msd_blk_read]
    mov qword [rdi + blockdev_t.read], rax
    mov eax, dword [rbx + msd_dev_t.block_size]
    mov dword [rdi + blockdev_t.block_size], eax
    mov rax, qword [rbx + msd_dev_t.num_blocks]
    mov qword [rdi + blockdev_t.num_blocks], rax
    mov qword [rdi + blockdev_t.priv], rbx
    mov dword [rbx + msd_dev_t.life], MSD_LIFE_READY
    call blk_register

    mov eax, dword [rbx + msd_dev_t.block_size]
    LOG_HEX "[USB MSD] block size: ", rax
    mov rax, qword [rbx + msd_dev_t.num_blocks]
    LOG_HEX "[USB MSD] block count: ", rax
    mov eax, 1
    jmp .out

.bad_geometry:
    PRINT_INLINE "[USB MSD] Unsupported block size"
.fail:
    PRINT_INLINE "[USB MSD] Init failed, device disabled"
    mov dword [rbx + msd_dev_t.life], MSD_LIFE_DEAD
    xor eax, eax
.out:
    pop r12
    pop rbx
    ret


msd_clear_cdb:
    xor eax, eax
    mov qword [rdi + msd_dev_t.cdb], rax
    mov qword [rdi + msd_dev_t.cdb + 8], rax
    ret

msd_delay:
    mov ecx, MSD_RETRY_DELAY
.spin:
    pause
    dec ecx
    jnz .spin
    ret


; msd backend
msd_blk_read:
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov rbx, qword [rdi + blockdev_t.priv]
    cmp dword [rbx + msd_dev_t.life], MSD_LIFE_READY
    jne .fail
    mov r12, rsi        ; lba
    mov r13, rdx        ; blocks left
    mov r14, rcx        ; destination

.chunk:
    test r13, r13
    jz .ok
    mov r15, r13        ; n = min(left, chunk_blocks)
    mov eax, dword [rbx + msd_dev_t.chunk_blocks]
    cmp r15, rax
    jbe .n_ok
    mov r15, rax
.n_ok:
    lea rax, [r12 + r15]
    shr rax, 32
    jnz .fail           ; READ(10) only reaches 2^32 blocks

    ; READ(10): op 0x28, LBA big-endian at +2, count big-endian at +7
    mov rdi, rbx
    call msd_clear_cdb
    mov byte [rbx + msd_dev_t.cdb], 0x28
    mov eax, r12d
    bswap eax
    mov dword [rbx + msd_dev_t.cdb + 2], eax
    mov eax, r15d
    xchg al, ah
    mov word [rbx + msd_dev_t.cdb + 7], ax

    mov edx, r15d
    imul edx, dword [rbx + msd_dev_t.block_size]    ; data length
    mov rdi, rbx
    mov esi, 10
    call msd_exec
    test eax, eax
    jnz .fail

    ;bounce buffer -> caller's buffer
    mov rsi, qword [rbx + msd_dev_t.dma]
    add rsi, MSD_DATA_OFF
    mov rdi, r14
    mov ecx, r15d
    imul ecx, dword [rbx + msd_dev_t.block_size]
    cld
    rep movsb
    mov r14, rdi        ; advance destination
    add r12, r15
    sub r13, r15
    jmp .chunk

.ok:
    mov eax, 1
    jmp .out
.fail:
    xor eax, eax
.out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; msd_exec CDB must already be in m.cdb
; IN RDI = msd_dev_t*, ESI = CDB length, EDX = data length
; OUT EAX = 0 good, 1 command failed / short transfer, 2 transport error
; a transport error kills the device
msd_exec:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12d, edx
    mov r13, qword [rbx + msd_dev_t.dma]

    mov eax, dword [rbx + msd_dev_t.life]
    cmp eax, MSD_LIFE_NEW
    je .alive
    cmp eax, MSD_LIFE_READY
    jne .refuse
.alive:
    ; --- build the CBW (31 bytes) ---
    mov dword [r13 + MSD_CBW_OFF + 0], MSD_CBW_SIG
    mov eax, dword [rbx + msd_dev_t.tag]
    inc eax
    mov dword [rbx + msd_dev_t.tag], eax
    mov dword [r13 + MSD_CBW_OFF + 4], eax
    mov dword [r13 + MSD_CBW_OFF + 8], r12d
    mov byte [r13 + MSD_CBW_OFF + 12], 0
    test r12d, r12d
    jz .dir_ok
    mov byte [r13 + MSD_CBW_OFF + 12], 0x80     ; device -> host
.dir_ok:
    mov byte [r13 + MSD_CBW_OFF + 13], 0        ; LUN 0
    mov byte [r13 + MSD_CBW_OFF + 14], sil      ; CDB length
    lea rdi, [r13 + MSD_CBW_OFF + 15]
    lea rsi, [rbx + msd_dev_t.cdb]
    mov ecx, 16
    cld
    rep movsb

    ; --- phase 1 send the CBW on Bulk OUT
    mov dword [rbx + msd_dev_t.result], 0
    mov dword [rbx + msd_dev_t.pending], 1
    mov dword [rbx + msd_dev_t.wait], 1
    mov rdi, qword [rbx + msd_dev_t.ep_out]
    lea rsi, [r13 + MSD_CBW_OFF]
    mov edx, 31
    mov ecx, ((TRB_TYPE_NORMAL << TRB_TYPE_SHIFT) | (TRB_CTRL_IOC_BIT))
    call msd_enqueue
    mov rdi, rbx
    mov rsi, qword [rbx + msd_dev_t.ep_out]
    call msd_ring
    mov rdi, rbx
    call msd_wait
    test eax, eax
    jnz .dead

    ; --- phase 2: data IN (optional) + CSW IN ---
    mov qword [r13 + MSD_CSW_OFF], 0
    mov qword [r13 + MSD_CSW_OFF + 8], 0
    mov dword [rbx + msd_dev_t.result], 0
    mov dword [rbx + msd_dev_t.pending], 1
    test r12d, r12d
    jz .pending_set
    mov dword [rbx + msd_dev_t.pending], 2
.pending_set:
    mov dword [rbx +msd_dev_t.wait], 1

    test r12d, r12d
    jz .queue_csw
    mov rdi, qword [rbx +msd_dev_t.ep_in]
    lea rsi, [r13 + MSD_DATA_OFF]
    mov edx, r12d
    mov ecx, ((TRB_TYPE_NORMAL << TRB_TYPE_SHIFT) | (TRB_CTRL_IOC_BIT) | (TRB_CTRL_ISP_BIT))
    call msd_enqueue
.queue_csw:
    mov rdi, qword [rbx + msd_dev_t.ep_in]
    lea rsi, [r13 + MSD_CSW_OFF]
    mov edx, 13
    mov ecx, ((TRB_TYPE_NORMAL << TRB_TYPE_SHIFT) | (TRB_CTRL_IOC_BIT))
    call msd_enqueue
    mov rdi, rbx
    mov rsi, qword [rbx + msd_dev_t.ep_in]
    call msd_ring
    mov rdi, rbx
    call msd_wait
    test eax, eax
    jnz .dead

    ; --- validate the CSW ---
    cmp dword [r13 + MSD_CSW_OFF], MSD_CSW_SIG
    jne .dead
    mov eax, dword [r13 + MSD_CSW_OFF + 4]
    cmp eax, dword [rbx +msd_dev_t.tag]
    jne .dead
    movzx eax, byte [r13 + MSD_CSW_OFF + 12]
    cmp eax, 1
    ja .dead        ; phase error
    test eax, eax
    jnz .out        ; command failed
    cmp dword [r13 + MSD_CSW_OFF + 8], 0
    je .out
    mov eax, 1
    jmp .out

.dead:
    PRINT_INLINE "[USB MSD] Transport error, device disabled"
    mov dword [rbx + msd_dev_t.life], MSD_LIFE_DEAD
.refuse:
    mov eax, 2
.out:
    pop r13
    pop r12
    pop rbx
    ret



msd_wait:
    mov ecx, MSD_TIMEOUT_SPINS
.spin:
    cmp dword [rbx + msd_dev_t.wait], 2
    je .done
    pause
    dec ecx
    jnz .spin

    PRINT_INLINE "[USB MSD] wait timeout"
    mov eax, dword [rbx + msd_dev_t.pending]
    LOG_HEX "   pending: ", rax
    mov rax, qword [rel op_base]
    mov eax, dword [rax + XHCI_USBSTS]
    LOG_HEX "   USBSTS: ", rax

    mov dword [rbx + msd_dev_t.wait], 0
    mov eax, 0xFF
    ret
.done:
    mov dword [rbx + msd_dev_t.wait], 0
    mov eax, dword [rbx + msd_dev_t.result]
    ret


msd_enqueue:
    mov r8d, edx
    mov r9d, ecx
    mov rax, rsi
    VIRT_TO_PHYS rax
    mov rsi, rax
    mov rdx, r8
    mov rcx, r9
    lea rdi, [rdi + usb_endpoint_t.tr_mgr]
    jmp hcd_tr_enqueue          ;tail call


msd_ring:
    mov rax, qword [rdi + msd_dev_t.dev]
    movzx ecx, byte [rax + usb_device_t.slot_id]
    movzx eax, byte [rsi + usb_endpoint_t.dci]
    mov rdx, qword [rel doorbell_base]
    mov dword [rdx + rcx * 4], eax
    ret

