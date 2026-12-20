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

## 2026-12-19 21:15
- Approved (grove approve) and run: restart of the guest at 12 GiB / 4 vCPUs, then xnulinux step 1
  (`harness/xnulinux-build/step1.sh`): xnulinux at e5dd545f0ff7, macOS-DroidVM at 68afa90f8a39 (cloned by the script).
  Fetched by the script and kept only on the guest disk: macOS SDK 26.1, Kernel Debug Kit 26.5.2 (25F84), Command Line
  Tools package, openstep_parser; LLVM 21 from apt.llvm.org.
- Result: finished without an error (only `git am` whitespace warnings); `out/k27/kernel-k27.macho` (24.6 MB) and the
  native kexts (XnuDisplay, XnuDrm, XnuEAN, XnuEthernet, XnuInput, XnuShm, XnuSysCfg, ...) built; guest disk use 9.4 GB.
  The script's last line already ran vm-xnu-rebuild.sh once, with no kernelcache, so no kernel collection is linked yet.
  Summary: `data/xnulinux-build/step1-summary.txt`. Wall time not recorded (log has no timestamps).
- Next: kernelcache for the link (awaiting approval), then step 2 again.
