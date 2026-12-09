[BITS 64]
DEFAULT REL

%include "platform/serial.inc"
%include "platform/memory.inc"
%include "platform/xhci.inc"

; =============================================================
; EXPORTATIONS
; =============================================================
global hid_ops

global xhci_submit_mouse_read
global mouse_data_buffer


; =============================================================
; IMPORTATIONS
; =============================================================
extern hcd_tr_enqueue               ; hcd/ring.asm
extern doorbell_base                ; hcd/init.asm
extern usb_hid_feed_keyboard

section .bss
align 4
mouse_data_buffer:      resb 8
kbd_data_buffer:        resb 8

section .rodata
alignb 8
hid_ops:
    istruc usb_class_ops
        at usb_class_ops.match
            dq hid_match
        at usb_class_ops.probe
            dq hid_probe
        at usb_class_ops.on_transfer
            dq hid_on_transfer
        at usb_class_ops.on_error
            dq hid_on_error
        at usb_class_ops.remove
            dq hid_remove
    iend


section .text

hid_match:
    movzx eax, byte [rdi + usb_interface_t.class]
    cmp al, USB_CLASS_HID
    jne .no_match

.ok:
    mov eax, 1
    ret

.no_match:
    xor eax, eax
    ret

hid_probe: ; (dev, iface, ep) -> set up, arm endpoints
    push rbx
    push r12
    push r13
    push r14

    PRINT_INLINE "[Debug] fonction probe appelé"

    mov r12, rdi        ; dev
    mov r13, rsi        ; iface
    xor r14, r14        ; endpoint Interrupt IN trouvé



    ; Parcourir iface.endpoints pour trouver le premier endpoint Interrupt IN
    xor rbx, rbx
.find_ep_loop:
    cmp rbx, MAX_EPS_PER_IFACE
    jge .check_ep

    mov rax, qword [r13 + usb_interface_t.endpoints + rbx * 8]
    test rax, rax
    jz .next_ep

    ; Vérifier direction IN
    mov dl, byte [rax + usb_endpoint_t.attributes]
    and dl, 0x03
    cmp dl, 3
    jne .next_ep

    mov r14, rax
    jmp .check_ep

.next_ep:
    inc rbx
    jmp .find_ep_loop

.check_ep:
    test r14, r14
    jz .done

    ; Choisir un buffer temporaire selon le protocole
    movzx eax, byte [r13 + usb_interface_t.protocol]
    cmp al, HID_PROTOCOL_KEYBOARD
    je .use_kbd_buf
    lea rbx, [rel mouse_data_buffer]
    jmp .arm_read

.use_kbd_buf:
    lea rbx, [rel kbd_data_buffer]

.arm_read:
    ; Enqueue Normal TRB sur r14.tr_mgr
    lea rdi, [r14 + usb_endpoint_t.tr_mgr]
    mov rax, rbx
    VIRT_TO_PHYS rax
    mov r8d, 8
    mov r9d, (1 << 10) | (1 << 5)
    call hcd_tr_enqueue

    ; Sonner le doorbell avec le vrai DCI de l'endpoint IN trouvé
    mov rdx, qword [rel doorbell_base]
    movzx ecx, byte [r12 + usb_device_t.slot_id]
    movzx eax, byte [r14 + usb_endpoint_t.dci]
    mov dword [rdx + rcx * 4], eax

    PRINT_INLINE "[USB HID] Endpoint Interrupt IN armé"

.done:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

hid_on_transfer: ; (dev, ep, buf, len) -> a report arrived
    push rbx
    push r12
    push r13
    push r14

    mov r12, rdi
    mov r13, rsi
    mov r14, qword [r13 + usb_endpoint_t.interface]

    test r13, r13
    jz .done
    test r14, r14
    jz .rearm

    movzx eax, byte [r14 + usb_interface_t.protocol]
    cmp al, HID_PROTOCOL_KEYBOARD
    je .is_keyboard
    cmp al, HID_PROTOCOL_MOUSE
    je .is_mouse
    jmp .rearm

.is_keyboard:
    lea rbx, [rel kbd_data_buffer]
    ; Décoder ici les 8 octets du rapport clavier
    movzx eax, byte [rbx + 0]
    LOG_HEX "KBD Modifiers : ", rax
    movzx eax, byte [rbx + 2]
    LOG_HEX "KBD Key1      : ", rax
    mov rsi, rbx
    call usb_hid_feed_keyboard
    jmp .rearm

.is_mouse:
    lea rbx, [rel mouse_data_buffer]
    ; Décoder ici le rapport souris
    movzx eax, byte [rbx + 0]
    LOG_HEX "Mouse Buttons : ", rax
    movzx rax, byte [rbx + 1]
    LOG_HEX "Mouse dX      : ", rax
    movzx rax, byte [rbx + 2]
    LOG_HEX "Mouse dY      : ", rax

.rearm:
    ; Rearmer un nouveau Normal TRB sur ep.tr_mgr
    lea rdi, [r13 + usb_endpoint_t.tr_mgr]
    mov rax, rbx
    VIRT_TO_PHYS rax
    mov r8d, 8
    mov r9d, (1 << 10) | (1 << 5)
    call hcd_tr_enqueue

    ; Sonner le doorbell
    mov rdx, qword [rel doorbell_base]
    movzx ecx, byte [r12 + usb_device_t.slot_id]
    movzx eax, byte [r13 + usb_endpoint_t.dci]
    mov dword [rdx + rcx * 4], eax

.done:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

hid_on_error:
    ret

hid_remove:
    ret

; =============================================================
; xhci_submit_mouse_read
; Ajoute un TRB de lecture sur l'anneau de l'EP1 IN
; Entrée : RDI = usb_device_t*
; =============================================================
xhci_submit_mouse_read:
    push r12
    mov r12, rdi

    mov r8, qword [r12 + usb_device_t.endpoints + 3 * 8]
    test r8, r8
    jz .no_endpoint


    lea rdi, [r8 + usb_endpoint_t.tr_mgr]

    ; DWORD 0 & 1 Adresse physique du buffer
    lea rax, [rel mouse_data_buffer]
    VIRT_TO_PHYS rax

    ; DWORD 2 : Longueur du transfert (8 octets)
    mov r8d, 8

    ; DWORD 3 : TRB Type = 1 | IOC
    mov r9d, (1 << 10) | (1 << 5)

    call hcd_tr_enqueue

    ; Sonner le doorbell
    mov rdx, qword [rel doorbell_base]
    mov ecx, dword [r12 + usb_device_t.slot_id]
    mov dword [rdx + rcx * 4], 3

    PRINT_INLINE "[USB HID] Demande de lecture envoyée à la souris !"

.no_endpoint:
    pop r12
    ret