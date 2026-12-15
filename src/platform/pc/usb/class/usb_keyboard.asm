[BITS 64]
DEFAULT REL


%include "platform/serial.inc"
%include "platform/memory.inc"
%include "platform/xhci.inc"
%include "platform/input.inc"

%define HID_KEY_LEFT    0x50
%define HID_KEY_RIGHT   0x4F
%define HID_KEY_UP      0x52
%define HID_KEY_DOWN    0x51

%define HID_KEY_CONFIRM 0x1D
%define HID_KEY_CANCEL  0x1B
%define HID_KEY_MENU    0x06


global usb_hid_feed_keyboard

extern key_left, key_right, key_up, key_down
extern key_left_events, key_right_events, key_up_events, key_down_events
extern key_confirm, key_cancel, key_menu
extern key_confirm_events, key_cancel_events, key_menu_events


section .bss
    prev_kbd_report resb 8

section .text

; RSI = pointeur vers l buffer du rapport clavier (8 bytes)
usb_hid_feed_keyboard:
    push rbx
    push rcx
    push rdx
    push r8
    push r9
    push r10
    push r11

    lea r8, [rel prev_kbd_report]
    mov rax, [r8]
    LOG_HEX "[USB KBD] Valeur du transfère ", rax
    ; Détecter les touches apparues
    mov r9, 2
.check_pressed_loop:
    cmp r9, 8
    jge .check_released_init

    mov bl, byte [rsi + r9]
    test bl, bl
    jz .next_pressed_slot
    cmp bl, 0x01        ; ErrorRollOver
    je .next_pressed_slot

    mov r10, 2
    xor r11d, r11d
.search_prev:
    cmp r10, 8
    jge .was_not_pressed
    cmp bl, byte [r8 + r10]
    je .already_pressed
    inc r10
    jmp .search_prev

.was_not_pressed:
    mov cl, BTN_PRESSED
    mov dl, 1
    call handle_btn

.already_pressed:
.next_pressed_slot:
    inc r9
    jmp .check_pressed_loop

.check_released_init:
    mov r9, 2
.check_released_loop:
    cmp r9, 8
    jge .copy_report

    mov bl, byte [r8 + r9]
    test bl, bl
    jz .next_released_slot
    cmp bl, 0x01
    je .next_released_slot

    mov r10, 2
.search_curr:
    cmp r10, 8
    jge .was_released
    cmp bl, byte [rsi + r10]
    je .still_pressed
    inc r10
    jmp .search_curr

.was_released:
    mov cl, BTN_RELEASED
    mov dl, 0
    call handle_btn

.still_pressed:
.next_released_slot:
    inc r9
    jmp .check_released_loop

.copy_report:
    xor r9, r9
.copy_loop:
    cmp r9, 8
    jge .done
    mov al, byte [rsi + r9]
    mov byte [r8 + r9], al
    inc r9
    jmp .copy_loop

.done:
    pop r11
    pop r10
    pop r9
    pop r8
    pop rdx
    pop rcx
    pop rbx
    ret



handle_btn:
    LOG_HEX "Bouton géré : ", rbx
	cmp bl, HID_KEY_LEFT
	je .left

	cmp bl, HID_KEY_RIGHT
	je .right

	cmp bl, HID_KEY_UP
	je .up

	cmp bl, HID_KEY_DOWN
	je .down

	cmp bl, HID_KEY_CONFIRM
	je .confirm

	cmp bl, HID_KEY_CANCEL
	je .cancel

	cmp bl, HID_KEY_MENU
	je .menu

	ret

.left:
	mov byte [rel key_left], dl
	or byte [rel key_left_events], cl
	ret

.right:
	mov byte [rel key_right], dl
	or byte [rel key_right_events], cl
	ret

.up:
	mov byte [rel key_up], dl
	or byte [rel key_up_events], cl
	ret

.down:
	mov byte [rel key_down], dl
	or byte [rel key_down_events], cl
	ret

.confirm:
	mov byte [rel key_confirm], dl
	or byte [rel key_confirm_events], cl
	ret

.cancel:
	mov byte [rel key_cancel], dl
	or byte [rel key_cancel_events], cl
	ret

.menu:
	mov byte [rel key_menu], dl
	or byte [rel key_menu_events], cl
	ret

