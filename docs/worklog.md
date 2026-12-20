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

## 2026-12-19 22:05
- Approved and run: kernelcache member from Apple's 27.3 IPSW by range requests (23.3 MB; unpacked 82,149,376 bytes,
  sha256 matches scripts/apple-kc/macos.json); kept on the guest disk only.
- Step 2 (`vm-xnu-rebuild.sh`, `XNU_ASSERTIONS=0`): 3 min 29 s, exit 0; `kc.bin` 89,325,568 bytes and `kernel.macho` linked.
- Step 4's service in the 12 GiB guest (`harness/xnulinux-build/step2-4.sh`): `LINUX_MEM=3G CARVE_BASE=0x100000000`
  (the script's defaults are for 16 GB). After the guest reboot: cmdline `mem=3G nokaslr`, `xnulinux-fki` active, dmesg
  `fki: 8156 MiB at 0x100000000 for the foreign kernel's DRAM (outside the host's memory)`.
  `xnu.ko` (792 KB) and `fki.ko` (1.8 MB) build against the guest kernel 6.8.0-155; xnu.ko needs
  `KBUILD_EXTRA_SYMBOLS=fki-ko/Module.symvers` (xnulinux-boot.sh passes it).
- Guest kernel reports `CPU features: detected: Address authentication (IMP DEF algorithm)` (Apple's PAC), BTI, and
  `ARMv8.4 Translation Table Level`. Not recorded yet: TGran4/ID registers, boot time.
- Not run: `xnulinux-boot.sh` (needs ROOT_UUID/BOOT_UUID and a disk from mk-macvm-disk.sh). Nothing in the VM has run XNU.

## 2026-12-19 22:40
- Cold boot of the 12 GiB / 4 vCPU guest, from QEMU launch to the first answered ssh: 8.0 s (one run; guest's
  `systemd-analyze`: 1.7 s kernel + 4.2 s userspace). `data/guest-idregs/boottime.txt`.
- ID registers from inside the guest (`harness/guest-idregs/idregs.c`, `data/guest-idregs/idregs.txt`):
  ID_AA64ISAR1_EL1 = 0x0010101110211402: APA 0, API 4, GPA 0, GPI 1, i.e. IMP DEF address and generic authentication
  (Apple's algorithm), with FPAC. This matches the guest kernel's "Address authentication (IMP DEF algorithm)".
- TGran4 could NOT be read this way: Linux hides most of ID_AA64MMFR0_EL1 from EL0 (reads 0x10000111ff000000, the TGran
  nibbles are masked values, not the CPU's). The evidence that stage 1 supports 4 KiB is that the guest kernel runs with
  4 KiB pages. Reading the real register needs a kernel module in the guest (not done).
- Guest has no /dev/dri (QEMU started without a GPU device); `virtio_gpu` exists as a module in the guest kernel.
- The `qemu-hw-display-virtio-gpu(-gl)` packages installed earlier give only the virtio-bus device
  (`virtio-gpu-device`); the PCI variants (`-pci`, `-pci-gl`) are a separate package: awaiting approval.

## 2026-12-19 23:10
- Approved and installed: qemu-hw-display-virtio-gpu-pci(-gl), qemu-ui-opengl, qemu-ui-egl-headless (host); in the guest
  mesa-vulkan-drivers and vulkan-tools. Run with `harness/guest-venus/run.sh`; details in `data/guest-venus/result.txt`.
- Result: the guest gets a Venus virtio-gpu and a render node, but Venus fails on the host side (SUBMIT_3D returns
  ERR_UNSPEC, guest sees VK_ERROR_OUT_OF_HOST_MEMORY): GPU=auto is not working yet; GPU=off (llvmpipe) is. Cause unknown.
