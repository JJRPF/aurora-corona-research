#!/bin/sh
# Start the 4 KiB-page arm64 guest under QEMU/KVM. Usage: run.sh <workdir> [ram_mb] [vcpus] [extra qemu args...]
# <workdir> holds base.img (Ubuntu arm64 cloud image), seed.img (mkseed.sh). Creates disk.qcow2 as an overlay.
set -eu
W=${1:?workdir}; RAM=${2:-10240}; CPUS=${3:-4}; shift 3 2>/dev/null || shift $#
cd "$W"
[ -f disk.qcow2 ] || { qemu-img create -q -f qcow2 -b base.img -F qcow2 disk.qcow2 80G; }
[ -f vars.fd ] || cp /usr/share/edk2/aarch64/QEMU_VARS.fd vars.fd
exec qemu-system-aarch64 -M virt,gic-version=host -accel kvm -cpu host -smp "$CPUS" -m "$RAM" \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/aarch64/QEMU_EFI.fd \
  -drive if=pflash,format=raw,file=vars.fd \
  -drive if=virtio,format=qcow2,file=disk.qcow2 -drive if=virtio,format=raw,file=seed.img \
  -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=n0 \
  -display none -serial file:console.log -daemonize -pidfile qemu.pid "$@"
