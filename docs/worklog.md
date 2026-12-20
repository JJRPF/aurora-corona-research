# Work log

Running log of what was run on the machine and what it showed. Times are local.


## 2026-12-19 20:40
- Ran `harness/vmhost-check/run.sh` (read-only); output in `data/vmhost-check/host.txt`.
- Host: 16 KiB pages, 48-bit VA, KVM present, `paca`/`pacg` visible, no PIE flag. QEMU 11.1.4 starts with
  `-accel kvm -cpu host` ("kvm support: enabled"); a guest has not been booted yet, so 4 KiB stage-1 and PAC inside
  a guest are unverified.
- QEMU has no virtio-gpu device: Arch splits it into `qemu-hw-display-virtio-gpu-gl` (and `-pci-gl`), not installed.
  Needed for GPU=auto (task 7), not for GPU=off.
- Free memory about 12 GiB of 31 GiB; a 14 GiB guest needs memory freed first.
