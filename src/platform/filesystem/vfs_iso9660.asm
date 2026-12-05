[BITS 64]
DEFAULT REL

%include "platform/blockdev.inc"
%include "platform/serial.inc"

global iso_mount
global iso_mount_any
global iso_load_file
global iso_find_file

extern blk_read
extern blk_get
extern malloc

%define ISO_SECTOR      2048
%define ISO_PVD_LBA     16

section .bss
align 16
iso_sector_buf:     resb ISO_SECTOR
align 8
iso_bdev:           resq 1          ; blockdev_t* we are mounted on
iso_ratio:          resd 1          ; ISO sector size / device block size
iso_root_lba:       resd 1
iso_root_size:      resd 1




section .text

; ====================================================================
; iso_read_sectors (internal)
; Read ISO 2048-byte sectors through the block device, converting to
; the device's own block size (ratio = 1 for CD, 4 for a 512 B stick)
; IN : RDI = First ISO sector, RSI = count, RDX = destination
; OUT : RAX = 1 ok / 0 error
; ====================================================================
iso_read_sectors:
    mov rax, qword [rel iso_bdev]
    test rax, rax
    jz .fail
    mov ecx, dword [rel iso_ratio]
    imul rdi, rcx       ; device lba
    imul rsi, rcx       ; device block count
    mov rcx, rdx        ; buf
    mov rdx, rsi        ; count
    mov rsi, rdi        ; lba
    mov rdi, rax        ; bdev
    jmp blk_read        ; tail call
.fail:
    PRINT_INLINE "[ISO] iso_read : no bdev"
    xor eax, eax
    ret

; ==================================================================
; iso_mount
; In : RDI = blockdev_t*
; OUT : RAX = 1 if the device holds an ISO9660 volume, else 0
; ==================================================================
iso_mount:
    push rbx
    mov rbx, rdi

    mov ecx, dword [rbx + blockdev_t.block_size]
    test ecx, ecx
    jz .fail
    mov eax, ISO_SECTOR
    xor edx, edx
    div ecx     ; eax = ratio, edx = remainder
    test edx, edx
    jnz .fail       ; block size doesn't divide 2048 (or is bigger)
    mov dword [rel iso_ratio], eax
    mov qword [rel iso_bdev], rbx

    mov edi, ISO_PVD_LBA
    mov esi, 1
    lea rdx, [rel iso_sector_buf]
    call iso_read_sectors
    test rax, rax
    jz .read_failed
    PRINT_INLINE "[ISO] read ok"


    lea rsi, [rel iso_sector_buf]
    cmp byte [rsi], 1       ; Type 1 = Primary Volume Descriptor
    jne .bad_type
    cmp dword [rsi + 1], 'CD00'     ; "CD001"
    jne .bad_magic
    cmp byte [rsi + 5], '1'
    jne .bad_version

    ; Root directory record starts at offset 156 of the PVD
    mov eax, dword [rsi + 156 + 2] ; extent LBA
    mov dword [rel iso_root_lba], eax
    mov eax, dword [rsi + 156 + 10] ; data length
    mov dword [rel iso_root_size], eax

    mov eax, 1
    pop rbx
    ret

.read_failed:
    PRINT_INLINE "[ISO] Read failed]"
    jmp .fail_clear
.bad_type:
    PRINT_INLINE "[ISO] type byte !- 1"
    jmp .fail_clear
.bad_magic:
    PRINT_INLINE "[ISO] no CD00"
    jmp .fail_clear
.bad_version:
    PRINT_INLINE "[ISO] not CD001"

.fail_clear:
    mov qword [rel iso_bdev], 0
.fail:
    xor eax, eax
    pop rbx
    ret

; ==================================================================
; iso_mount_any
; Tries every registered block device until one holds an ISO9660 volume.
; OUT : RAX = 1 mounted / 0 nothing found
; ===================================================================
iso_mount_any:
    push rbx
    xor ebx, ebx
.next:
    mov edi, ebx
    call blk_get
    test rax, rax
    jz .none        ; ran out of devices
    mov rdi, rax
    call iso_mount
    test rax, rax
    jnz .done       ; rax = 1
    inc ebx
    jmp .next
.none:
    PRINT_INLINE "[ISO9660] No block device holds an ISO9660 volume"
    xor eax, eax
.done:
    pop rbx
    ret


; ==================================================================
; iso_name_match (internal, clobbers rax, r8, r9)
; Case-insensitive compare of a path component against a directory entry.
; If the query has no ';', the ";version" suffix of the entry is ignored,
; so "STATS.DAT" matches "STATS.DAT;1". "STATS.DAT;1" still works too
;
; IN :
;       RDI = query
;       RDX = query length
;       RSI = entry name
;       RCX = entry length
; OUT :
;       RAX = 1 match / 0 no match
; ===================================================================
iso_name_match:
    xor r8d, r8d
.q_scan:        ; does the query contain ';' ?
    cmp r8, rdx
    jae .no_semicolon
    cmp byte [rdi + r8], ';'
    je .compare
    inc r8
    jmp .q_scan

.no_semicolon:      ; cut the entry at its ';'
    xor r8d, r8d
.e_scan:
    cmp r8, rcx
    jae .compare
    cmp byte [rsi + r8], ';'
    je .cut
    inc r8
    jmp .e_scan
.cut:
    mov rcx, r8

.compare:
    cmp rcx, rdx
    jne .no
    xor r8d, r8d
.cmp_loop:
    cmp r8, rcx
    jae .yes
    movzx eax, byte [rdi + r8]
    movzx r9d, byte [rsi + r8]
    cmp al, 'a'
    jb .a_ok
    cmp al, 'z'
    ja .a_ok
    sub al, 32
.a_ok:
    cmp r9b, 'a'
    jb .b_ok
    cmp r9b, 'z'
    ja .b_ok
    sub r9b, 32
.b_ok:
    cmp al, r9b
    jne .no
    inc r8
    jmp .cmp_loop
.yes:
    mov eax, 1
    ret
.no:
    xor eax, eax
    ret
; ------------------------------------------------------------------
; iso_find_file
; Entrée : RDI = Pointeur vers le nom du fichier (ex: "STATS.DAT;1", terminé par 0)
; Sorties :
;   RAX = LBA (Secteur de départ du fichier), ou 0 si introuvable
;   RCX = Taille du fichier en octets
; ------------------------------------------------------------------
iso_find_file:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15


    ; Sauvegarder le pointeur du nom de fichier cherché
    mov r12, rdi
    cmp qword [rel iso_bdev], 0
    je .notfound
    mov r14d, dword [rel iso_root_lba]  ; r14 = current directory sector
    mov r15d, dword [rel iso_root_size] ; r15 = bytes of directoy left

.component:
    cmp byte [r12], '/'     ; skip leading / repeated '/'
    jne .measure
    inc r12
    jmp .component

.measure:
    xor r13d, r13d      ; r13 component length
.mlen:
    mov al, byte [r12 + r13]
    test al, al
    jz .mdone
    cmp al, '/'
    je .mdone
    inc r13
    jmp .mlen
.mdone:
    test r13, r13
    jz .notfound        ; empty path
    xor ebp, ebp        ; ebp = 1 if a directory is expected here
    cmp al, '/'
    jne .dir_sector
    mov ebp, 1

.dir_sector:
    test r15d, r15d
    jz .notfound
    mov rdi, r14
    mov esi, 1
    lea rdx, [rel iso_sector_buf]
    call iso_read_sectors
    test rax, rax
    jz .notfound
    lea rbx, [rel iso_sector_buf]

.record:
    lea rax, [rel iso_sector_buf + ISO_SECTOR]
    cmp rbx, rax
    jae .next_sector
    movzx eax, byte [rbx]       ; record length
    test eax, eax
    jz .next_sector             ; zero padding: rest of the sector is empty

    movzx ecx, byte [rbx + 32]  ; name length
    lea rsi, [rbx + 33]         ; name
    mov rdi, r12
    mov rdx, r13
    call iso_name_match
    test eax, eax
    jz .next_record

    test byte [rbx + 25], 2     ; flags: bit 1 = directory
    jnz .is_dir
    test ebp, ebp
    jnz .next_record            ; we want a directoy, this is a file
    mov eax, dword [rbx + 2]    ; extent LBA
    mov ecx, dword [rbx + 10]   ; size
    jmp .done

.is_dir:
    test ebp, ebp
    jz .next_record             ; we want a file, this is a directory
    mov r14d, dword [rbx + 2]
    mov r15d, dword [rbx + 10]
    lea r12, [r12 + r13 + 1]        ; skip the name and its '/'
    jmp .component

.next_record:
    movzx eax, byte [rbx]
    add rbx, rax
    jmp .record

.next_sector:                   ; directories can span several sectors
    cmp r15d, ISO_SECTOR
    jbe .notfound
    sub r15, ISO_SECTOR
    inc r14
    jmp .dir_sector

.notfound:
    PRINT_INLINE "[Filesystem] File not found"
    xor eax, eax
    xor ecx, ecx

.done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret


; ------------------------------------------------------------------
; iso_load_file
; Entrée : RDI = Pointeur vers le nom du fichier ("STATS.DAT;1", 0)
; Sorties :
;   RAX = Pointeur vers le fichier chargé en RAM (ou 0 si erreur)
;   RCX = Taille exacte du fichier en octets (ou 0 si erreur)
; ------------------------------------------------------------------
iso_load_file:
    push rbx
    push r12
    push r13
    push r14

    ; trouver le fichier sur le CD
    call iso_find_file
    test rax, rax
    jz .read_failed

    mov r12, rax        ; first sector
    mov r13, rcx        ; size

    lea rbx, [r13 + ISO_SECTOR - 1]
    shr rbx, 11         ; rbx = number of ISO sectors

    mov rdi, rbx
    shl rdi, 11
    call malloc
    test rax, rax
    jz .error
    mov r14, rax

    mov rdi, r12
    mov rsi, rbx
    mov rdx, r14
    call iso_read_sectors   ; one request, the backend splits it
    test rax, rax
    jz .bad_sig               ; TODO: free r14

    mov rax, r14
    mov rcx, r13
    jmp .out

.read_failed:
    PRINT_INLINE "[ISO] PVD read failed"
    jmp .error

.bad_sig:
    PRINT_INLINE "[ISO] no CD001 at sector 16"
.error:

    xor eax, eax
    xor ecx, ecx
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
