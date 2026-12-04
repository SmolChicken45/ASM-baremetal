[BITS 64]
DEFAULT REL


%include "platform/serial.inc"
%include "platform/memory.inc"
%include "platform/xhci.inc"


global msd_ops

section .bss

msd_ops:
    istruc usb_class_ops
        at usb_class_ops.match,     dq msd_match
        at usb_class_ops.probe,     dq msd_probe
        at usb_class_ops.on_transfer, dq msd_on_transfer
        at usb_class_ops.on_error,  dq msd_on_error
        at usb_class_ops.remove,    dq msd_remove
    iend

section .text

msd_match:
    ret

msd_probe:
    ret

msd_on_transfer:
    ret

msd_on_error:
    ret

msd_remove:
    ret