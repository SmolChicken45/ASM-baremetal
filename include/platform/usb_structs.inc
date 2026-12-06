%ifndef XHCI_RING_INC
%include "platform/xhci_ring_mgr.inc"
%endif

%ifndef BLOCKDEV_INC
%include "platform/blockdev.inc"
%endif

%ifndef USB_STRUCTS_INC
%define USB_STRUCTS_INC

%define MAX_USB_DEVICES         16
%define MAX_ENDPOINTS           64  ; Nombre max d'Endpoints actifs simultanément dans tout l'OS
%define MAX_INTERFACES          32
%define MAX_IFACES_PER_DEVICE   8
%define MAX_EPS_PER_IFACE       4


struc usb_endpoint_t
    .is_allocated       resb 1
    .dci                resb 1  ; Device Context Index (1 à 31)
    .address            resb 1  ; bEndpointAddress
    .attributes         resb 1  ; bmAttributes
    .max_packet         resw 1  ;
    .interval           resb 1  ; raw bInterval
    alignb 8
    .parent_device      resq 1  ; Pointeur vers le usb_device_t propriétaire
    .interface          resq 1  ; NULL for EP0
    .tr_mgr             resb tr_manager_t_size
    alignb 8
endstruc

struc usb_interface_t
    .is_allocated       resb 1
    .number             resb 1  ; bInterfaceNumber
    .alt_setting        resb 1
    .class              resb 1
    .subclass           resb 1
    .protocol           resb 1
    .num_endpoints      resb 1
    alignb 8
    .parent_device      resq 1
    .ops                resq 1  ; usb_class_ops, or 0 if nobody matched
    .driver_data        resq 1  ; owned by the class driver
    .class_desc         resq 1  ; pointer into dev.config_desc, or 0
    .endpoints          resq MAX_EPS_PER_IFACE

endstruc

; Structure qui représente 1 périphérique USB
struc usb_device_t
    .is_allocated       resb 1  ; 0 = Libre, 1 = Utilisé
    .slot_id            resb 1
    .port_id            resb 1
    .speed              resb 1
    .state              resd 1  ; DEV_STATE_IDLE
    .num_interface      resb 1
    alignb 8
    .input_ctx_virt     resq 1
    .output_ctx_virt    resq 1
    .input_ctx_phys     resq 1
    .output_ctx_phys    resq 1

    ; Les tampons de descripteurs
    .device_desc        resb 18
    .config_desc        resb 256


    ; Un tableau de pointeurs vers les usb_endpoint_t alloués
    alignb 8
    .interfaces         resq MAX_IFACES_PER_DEVICE
    .endpoints          resq 32
endstruc

struc usb_class_ops
    .match              resq 1  ; (interface_desc) -> do you want this interface
    .probe              resq 1  ; (dev, iface, ep) -> set up, arm endpoints
    .on_transfer        resq 1  ; (dev, ep, buf, len) -> a report arrived
    .on_error           resq 1  ; (dev, ep, completion_code)
    .remove             resq 1  ; (dev) -> unplugged
endstruc


struc msd_dev_t
    .life               resd 1
    .wait               resd 1  ; 0 idle, 1 waiting for events, 2 done
    .pending            resd 1  ; completion event still expected
    .result             resd 1  ; 0 ok, else xHCI completion code / 0xFF timeout
    .tag                resd 1
    .block_size         resd 1
    .chunk_blocks      resd 1  ; blocks that fit in the bounce buffer
    alignb 8
    .dev                resq 1  ; usb_device_t*
    .iface              resq 1  ; usb_interface_t*
    .ep_in              resq 1  ; bulk IN usb_endpoint_t*
    .ep_out             resq 1  ; bulk OUT usb_endpoint_t*
    .dma                resq 1  ; virtual address of this device's DMA area
    .num_blocks         resq 1
    .cdb                resb 16
    .bdev               resb blockdev_t_size
    alignb 8
endstruc

%endif