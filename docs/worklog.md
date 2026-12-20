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

## 2026-12-19 20:50
- Installed on the host (approved): qemu-hw-display-virtio-gpu(-gl), qemu-img, edk2-aarch64, mtools.
- Guest: Ubuntu 24.04 arm64 cloud image (577 MB, sha256 checked against Canonical's SHA256SUMS), booted with
  `harness/guest-4k/{mkseed,run}.sh`: QEMU `-M virt,gic-version=host -accel kvm -cpu host`, 4 vCPUs, 10 GiB, UEFI.
- Result (`data/guest-4k/guest-check.txt`, from `guest-check.sh`): guest kernel 6.8.0-155-generic, `getconf PAGESIZE`
  4096, `CONFIG_ARM64_4K_PAGES=y`, `VA_BITS=48`, `PTR_AUTH_KERNEL=y`, `paca`/`pacg` in /proc/cpuinfo, no `pie`.
  Task 3 passes except for the 14 GiB size: 10 GiB was used because about 12.9 GiB was free on the host.
  The guest's dmesg was not readable as the `dev` user, so the kernel's own PAC and granule messages are not recorded.
- Not yet measured: TGran4 and PAC algorithm ID registers; cold boot time.
