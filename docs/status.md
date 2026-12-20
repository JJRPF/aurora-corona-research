# Where the work stands (2026-12-19)

Started. Nothing measured yet.

## The short version

* Host: KVM present, CPU has PAC; QEMU 11.1.4 (no virtio-gpu device package yet), virglrenderer 1.3.0, libkrun 1.19.8 and muvm 0.7.0 installed 2026-12-19.

## Next
* aurora-corona#2: host check done (data/vmhost-check); guest 4 KiB + PAC confirmed (data/guest-4k); xnulinux steps 1, 2, 4 done in the 4 KiB guest, fki.ko loads with the carve-out; cold boot to ssh 8 s, PAC is IMP DEF + FPAC (data/guest-idregs); Venus: guest gets a render node but the host renderer fails (data/guest-venus); blocked at task 5 (macOS disk); next, a 4 KiB guest under QEMU/KVM with PAC visible.
