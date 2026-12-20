#!/bin/sh
# Start the guest like harness/guest-4k/run.sh but with a Venus virtio-gpu (needs qemu-hw-display-virtio-gpu-pci-gl,
# qemu-ui-opengl, qemu-ui-egl-headless). Usage: run.sh <workdir> [ram_mb]. Check inside: sudo VK_DRIVER_FILES=/usr/share/vulkan/icd.d/virtio_icd.json vulkaninfo --summary
W=${1:?workdir}; cd "$W"; RAM=${2:-12288}; rm -f qemu.pid
VKR_DEBUG=all VIRGL_DEBUG=verbose nohup qemu-system-aarch64 -M virt,gic-version=host -accel kvm -cpu host -smp 4 -m "$RAM" \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/aarch64/QEMU_EFI.fd -drive if=pflash,format=raw,file=vars.fd \
  -drive if=virtio,format=qcow2,file=disk.qcow2 -drive if=virtio,format=raw,file=seed.img \
  -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=n0 \
  -device virtio-gpu-gl-pci,venus=on,blob=on,hostmem=4G -display egl-headless,rendernode=/dev/dri/renderD128 \
  -serial file:console.log -pidfile qemu.pid >qemu.out 2>&1 &
