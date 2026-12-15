[BITS 64]
DEFAULT REL

%include "platform/serial.inc"
%include "platform/xhci.inc"
%include "platform/memory.inc"

; ==============================================
; EXPORTATIONS
; ==============================================
global core_usb_alloc_device
global core_usb_free_device
global core_usb_alloc_interface
global core_usb_free_interface
global core_usb_alloc_endpoint
global core_usb_free_endpoint


global core_usb_get_device_by_port
global core_usb_get_device_by_slot
global core_usb_get_device_waiting_slot

global usb_input_ctx_pool
global usb_output_ctx_pool
global usb_ep_ring_pool


extern hcd_tr_init


; ==============================================
; SECTION DES POOLS EN MÉMOIRE
; ==============================================
section .bss

alignb 16
usb_device_pool:        resb (usb_device_t_size * MAX_USB_DEVICES)

alignb 16
usb_interface_pool:     resb (usb_interface_t_size * MAX_INTERFACES)

alignb 16
usb_endpoint_pool:      resb (usb_endpoint_t_size * MAX_ENDPOINTS)

alignb 4096
usb_input_ctx_pool:     resb (4096 * MAX_USB_DEVICES)
alignb 4096
usb_output_ctx_pool:    resb (4096 * MAX_USB_DEVICES)

alignb 4096
usb_ep_ring_pool:       resb (4096 * MAX_ENDPOINTS)


section .text
; ==============================================
; SECTION CODE - GESTIONNAIRE DE MÉMOIRE
; ==============================================


; ==============================================
; core_usb_alloc_device
; Retourne :
;       RAX = Pointeur vers usb_device_t, ou 0 si plein
;       RCX = Index (0 à MAX_USB_DEVICES-1)
; ==============================================
core_usb_alloc_device:

    lea r8, [rel usb_device_pool]
    xor rcx, rcx

.loop_dev:
    cmp rcx, MAX_USB_DEVICES
    jae .pool_full

    cmp byte [r8 + usb_device_t.is_allocated], 0
    je .found_dev

    add r8, usb_device_t_size
    inc rcx
    jmp .loop_dev

.found_dev:
    ; Mettre le struct à 0
    mov rdi, r8
    mov esi, usb_device_t_size
    call core_zero_mem


    mov byte [r8 + usb_device_t.is_allocated], 1

    mov rax, rcx
    shl rax, 12         ; RAX = Index * 4096
    lea r9, [rel usb_input_ctx_pool]
    add r9, rax         ; Pointeur vers la page 4K
    mov qword [r8 + usb_device_t.input_ctx_virt], r9
    VIRT_TO_PHYS r9
    mov qword [r8 + usb_device_t.input_ctx_phys], r9
    lea r9, [rel usb_output_ctx_pool]
    add r9, rax
    mov qword [r8 + usb_device_t.output_ctx_virt], r9
    VIRT_TO_PHYS r9
    mov qword [r8 + usb_device_t.output_ctx_phys], r9
    mov rax, r8

    ret

.pool_full:
    PRINT_INLINE "[USB Pool] ERREUR : Aucun périphérique disponible."
    xor rax, rax

    ret


; ==============================================
; core_usb_free_device
; Entrée : RDI = Pointeur vers le usb_device_t à libérer
; ==============================================
core_usb_free_device:
    test rdi, rdi
    jz .done
    push rbx
    push r12
    mov r12, rdi

    xor rbx, rbx
.free_iface_loop:
    cmp rbx, MAX_IFACES_PER_DEVICE
    jae .done_iface

    mov rdi, qword [r12 + usb_device_t.interfaces + rbx * 8]
    test rdi, rdi
    jz .next_iface

    call core_usb_free_interface

.next_iface:
    inc rbx
    jmp .free_iface_loop

.done_iface:

    xor rbx, rbx
.free_ep_loop:
    cmp rbx, 32
    jae .done_ep

    mov rdi, qword [r12 + usb_device_t.endpoints + rbx * 8]
    test rdi, rdi
    jz .next_ep

    call core_usb_free_endpoint

.next_ep:
    inc rbx
    jmp .free_ep_loop

.done_ep:
    mov byte [r12 + usb_device_t.is_allocated], 0
    PRINT_INLINE "[Debug] free device"
    pop r12
    pop rbx
.done:
    ret

; ==============================================
; core_usb_alloc_interface
; Entrée :
;       RDI = Pointeur vers usb_device_t parent
; Retourne :
;       RAX = Pointeur vers usb_interface_t, ou 0 si plein
; ==============================================
core_usb_alloc_interface:
    mov r10, rdi

    ; find a free slot in device.interfaces[]
    xor r11d, r11d
.find_slot:
    cmp r11d, MAX_IFACES_PER_DEVICE
    jae .fail
    cmp qword [r10 + usb_device_t.interfaces + r11*8], 0
    je .scan_start
    inc r11d
    jmp .find_slot

    ; find a free interface in the pool
.scan_start:

    lea r8, [rel usb_interface_pool]
    xor rcx, rcx

.scan:
    cmp ecx, MAX_INTERFACES
    jae .pool_full
    cmp byte [r8 + usb_interface_t.is_allocated], 0
    je .found
    add r8, usb_interface_t_size
    inc ecx
    jmp .scan

.found:
    ; Mettre le struct à 0
    mov rdi, r8
    mov esi, usb_interface_t_size
    call core_zero_mem

    mov byte [r8 + usb_interface_t.is_allocated], 1
    mov [r8 + usb_interface_t.parent_device], r10
    mov [r10 + usb_device_t.interfaces + r11*8], r8
    inc byte [r10 + usb_device_t.num_interface]

    mov rax, r8
    ret

.pool_full:
    PRINT_INLINE "[USB Pool] ERREUR : Aucun Interface disponible."
.fail:
    xor rax, rax
    ret



; ==============================================
; core_usb_free_interface
; Entré : RDI = Pointeur vers le usb_interface_t à libérer
; ==============================================
core_usb_free_interface:
    test rdi, rdi
    jz .done
    push rbx
    push r12
    mov rbx, rdi

    ; let the class driver clean up
    mov rax, [rbx + usb_interface_t.ops]
    test rax, rax
    jz .endpoints
    mov rax, [rax + usb_class_ops.remove]
    test rax, rax
    jz .endpoints
    mov rdi, rbx
    call rax

.endpoints:
    ; libérer les endpoints que l'interface possède
    xor r12d, r12d
.ep_loop:
    cmp r12d, MAX_EPS_PER_IFACE
    jae .unlink
    mov rdi, [rbx + usb_interface_t.endpoints + r12 * 8]
    test rdi, rdi
    jz .ep_next
    call core_usb_free_endpoint
.ep_next:
    inc r12d
    jmp .ep_loop

.unlink:
    ; Se retirer de device.interfaces[]
    mov rax, [rbx + usb_interface_t.parent_device]
    test rax, rax
    jz .free
    xor ecx, ecx
.dev_scan:
    cmp ecx, MAX_IFACES_PER_DEVICE
    jae .free
    cmp [rax + usb_device_t.interfaces + rcx * 8], rbx
    jne .dev_next
    mov qword [rax + usb_device_t.interfaces + rcx * 8], 0
    dec byte [rax + usb_device_t.num_interface]
    jmp .free
.dev_next:
    inc ecx
    jmp .dev_scan

.free:
    mov byte [rbx + usb_interface_t.is_allocated], 0    ; last
    pop r12
    pop rbx
.done:
    ret


; ==============================================
; core_usb_alloc_endpoint
; Entrée :
;       RDI = Pointeur vers usb_device_t parent
;       RSI = DCI
;       RDX = Interface, 0 for EP0
; Retourne :
;       RAX = Pointeur vers usb_endpoint_t, ou 0 si plein
;       RCX = Index
; ==============================================
core_usb_alloc_endpoint:
    mov r10, rdi
    mov r11, rsi

    cmp r11, 1
    jb  .fail
    cmp r11, 31
    ja  .fail

    cmp qword [r10 + usb_device_t.endpoints + r11 * 8], 0
    jne .fail

    test rdx, rdx
    jz .scan_start

    ; find a free slot in interface.endpoints[]
    xor r9d, r9d
.find_slot:
    cmp r9d, MAX_EPS_PER_IFACE
    jae .fail
    cmp qword [rdx + usb_interface_t.endpoints + r9 * 8], 0
    je .scan_start
    inc r9d
    jmp .find_slot

.scan_start:

    lea r8, [rel usb_endpoint_pool]
    xor rcx, rcx

.loop_ep:
    cmp rcx, MAX_ENDPOINTS
    jae .ep_pool_full

    cmp byte [r8 + usb_endpoint_t.is_allocated], 0
    je .found_ep

    add r8, usb_endpoint_t_size
    inc rcx
    jmp .loop_ep

.found_ep:
    ; Mettre le struct à 0
    mov rdi, r8
    mov esi, usb_endpoint_t_size
    call core_zero_mem

    mov byte [r8 + usb_endpoint_t.is_allocated], 1
    mov qword [r8 + usb_endpoint_t.parent_device], r10
    mov qword [r8 + usb_endpoint_t.interface], rdx
    mov byte [r8 + usb_endpoint_t.dci], r11b
    mov qword [r10 + usb_device_t.endpoints + r11 * 8], r8
    test rdx, rdx
    jz .no_iface
    mov [rdx + usb_interface_t.endpoints + r9 * 8], r8
.no_iface:

    ; Calculer l'adresse de la page 4K et initialiser tr_mgr
    mov rax, rcx
    shl rax, 12         ; Index * 4096
    lea r9, [rel usb_ep_ring_pool]
    add rax, r9

    ; zero le ring page
    mov rdi, rax
    mov esi, 4096
    call core_zero_mem

    ; initialiser tr_mgr
    push r8
    lea rdi, [r8 + usb_endpoint_t.tr_mgr]
    mov rsi, rax
    mov rdx, 256
    call hcd_tr_init
    pop r8

    ; Retourner le pointeur et l'index de l'anneau (rcx)
    mov rax, r8
    ret

.ep_pool_full:
    PRINT_INLINE "[USB Pool] ERREUR : Aucun Endpoint disponible."
.fail:
    xor rax, rax
    ret


; ==============================================
; core_usb_free_endpoint
; Entré : RDI = Pointeur vers le usb_endpoint_t à libérer
; ==============================================
core_usb_free_endpoint:
    test rdi, rdi
    jz .done_ep

    ; Se retirer de interface.endpoints[]
    mov rax, [rdi + usb_endpoint_t.interface]
    test rax, rax
    jz .iface_done
    xor ecx, ecx
.iface_scan:
    cmp ecx, MAX_EPS_PER_IFACE
    jae .iface_done
    cmp [rax + usb_interface_t.endpoints + rcx * 8], rdi
    jne .iface_next
    mov qword [rax + usb_interface_t.endpoints + rcx * 8], 0
    jmp .iface_done
.iface_next:
    inc ecx
    jmp .iface_scan

.iface_done:
    ; TODO utiliser DCI au lieu de faire un scan
    ; Se retirer de device.endpoints[]
    mov rax, [rdi + usb_endpoint_t.parent_device]
    test rax, rax
    jz .free
    xor ecx, ecx
.dev_scan:
    cmp ecx, 32
    jae .free
    cmp [rax + usb_device_t.endpoints + rcx * 8], rdi
    jne .dev_next
    mov qword [rax + usb_device_t.endpoints + rcx * 8], 0
    jmp .free
.dev_next:
    inc ecx
    jmp .dev_scan


.free:
    mov byte [rdi + usb_endpoint_t.is_allocated], 0
    PRINT_INLINE "[Debug] free endpoint"
.done_ep:
    ret


; ==============================================
; core_usb_get_device_by_port
; Entrée : DIL = Port ID
; Retourne : RAX = Pointeur vers usb_device_t, ou 0 si introuvable
; ==============================================
core_usb_get_device_by_port:
    lea r8, [rel usb_device_pool]
    xor rcx, rcx

.loop_port:
    cmp rcx, MAX_USB_DEVICES
    jae .not_found

    ; Vérifier si l'emplacement est actif
    cmp byte [r8 + usb_device_t.is_allocated], 1
    jne .next_port

    ; Vérifier si le Port ID correspond
    cmp byte [r8 + usb_device_t.port_id], dil
    je .found

.next_port:
    add r8, usb_device_t_size
    inc rcx
    jmp .loop_port

.not_found:
    xor rax, rax
    ret
.found:
    mov rax, r8
    ret


; ==============================================
; core_usb_get_device_by_slot
; Entrée : DIL = Slot ID
; Retourner : RAX = Pointeur vers usb_device_t, ou 0 si introuvable
; ==============================================
core_usb_get_device_by_slot:
    lea r8, [rel usb_device_pool]
    xor rcx, rcx

.loop_slot:
    cmp rcx, MAX_USB_DEVICES
    jae .not_found

    ; Vérifier si l'emplacement est actif
    cmp byte [r8 + usb_device_t.is_allocated], 1
    jne .next_slot

    ; Vérifier si le Slot ID correspond
    cmp byte [r8 + usb_device_t.slot_id], dil
    je .found

.next_slot:
    add r8, usb_device_t_size
    inc rcx
    jmp .loop_slot

.not_found:
    xor rax, rax
    ret
.found:
    mov rax, r8
    ret



; ==============================================
; core_usb_get_device_waiting_slot
; Retourne le premier périphérique dont l'état est DEV_STATE_WAIT_SLOT
; Retourne : RAX = Pointeur vers usb_device_t, ou 0 si introuvable
; ==============================================
core_usb_get_device_waiting_slot:
        lea r8, [rel usb_device_pool]
        xor rcx, rcx

    .loop_wait:
        cmp rcx, MAX_USB_DEVICES
        jae .not_found

        ; Vérifier si l'emplacement est actif
        cmp byte [r8 + usb_device_t.is_allocated], 1
        jne .next_wait

        ; Vérifier si le State correspond
        cmp byte [r8 + usb_device_t.state], DEV_STATE_WAIT_SLOT
        je .found

    .next_wait:
        add r8, usb_device_t_size
        inc rcx
        jmp .loop_wait

    .not_found:
        xor rax, rax
        ret
    .found:
        mov rax, r8
        ret

; RDI = start address, RSI = size in bytes
core_zero_mem:
    push rax
    push rcx
    push rdi
    cld                     ; make sure stosb moves forward
    xor eax, eax            ; AL = 0
    mov rcx, rsi
    rep stosb
    pop rdi
    pop rcx
    pop rax
    ret