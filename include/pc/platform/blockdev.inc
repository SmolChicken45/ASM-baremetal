%ifndef BLOCKDEV_INC
%define BLOCKDEV_INC

%define MAX_BLOCKDEVS 4
; read(blockdev_t*, lba, count, buf) -> rax = 1 ok / 0 error
;   - lba and count are in units of block_size
;   - the backend must accept ANY count
;   - buf must be at least count * block_size bytes
struc blockdev_t
    .read           resq 1
    .block_size     resd 1  ; 512 (USB stick), 2048 (CD-ROM)
    alignb 8
    .num_blocks     resq 1
    .priv           resq 1
endstruc

%endif