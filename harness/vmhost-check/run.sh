#!/bin/sh
# Read-only host check for running a 4 KiB-page arm64 Linux guest under KVM. Installs and writes nothing but stdout.
echo "## kernel"; uname -sr; uname -m; echo "pagesize $(getconf PAGESIZE)"
zcat /proc/config.gz 2>/dev/null | grep -E 'ARM64_[0-9]+K_PAGES=y|ARM64_VA_BITS=|ARM64_PTR_AUTH|CONFIG_KVM=|ARM64_PAN=|ARM64_BTI=' 
echo "## kvm"; ls -l /dev/kvm
echo "## cpu"; grep -m1 Features /proc/cpuinfo
grep -E 'CPU (implementer|part)' /proc/cpuinfo | sort | uniq -c
echo "midr_el1 $(cat /sys/devices/system/cpu/cpu0/regs/identification/midr_el1 2>&1)"
echo "## memory"; free -m | head -2; nproc
echo "## tools"; for t in qemu-system-aarch64 muvm krunkit; do printf '%s: ' $t; command -v $t || echo absent; done
qemu-system-aarch64 --version | head -1
echo "## qemu kvm probe"
printf 'info kvm\nquit\n' | timeout 20 qemu-system-aarch64 -M virt -accel kvm -cpu host -m 256 -display none -serial null -S -monitor stdio 2>&1 | grep -a 'kvm support'
echo "## qemu devices/displays"
qemu-system-aarch64 -device help 2>&1 | grep -i -E 'virtio-gpu|virtio-vga' || echo "no virtio-gpu device"
qemu-system-aarch64 -display help 2>&1 | sed -n 2,6p
