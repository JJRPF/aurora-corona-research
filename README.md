# aurora-corona research

Research for [aurora-corona](https://github.com/JJRPF/aurora-corona): can macOS run as a guest on Aurora Silicon
Linux, with Linux keeping the hardware? Hardware: 14" MacBook Pro M2 Pro (T6020, `apple,j414s`), 30 GB.
Software: Aurora Silicon Linux, kernel 7.3 (16 KiB pages), Mesa Borealis, system firmware 27.2, OS (stub)
firmware 13.5. The first question is aurora-corona#2: does [xnulinux](https://github.com/AFK-surf/xnulinux) boot
macOS 27 unchanged in a 4 KiB Linux VM under this Mac's KVM?

**Never here:** Apple code, decompiled or disassembled listings, kernelcaches, kexts, firmware, disk images, or
serial numbers, ECIDs and UDIDs. Reverse-engineering byproducts stay in private storage marked tainted; notes may
refer to them, never quote them.

Start with [docs/status.md](docs/status.md): where everything stands, in one page.
The full write-up is [docs/research.md](docs/research.md) and
[docs/worklog.md](docs/worklog.md) is the running log of what was run and what it showed.

## Findings

* None yet.

## Layout

| Path | What |
|---|---|
| `docs/` | `status.md` (one page), `research.md` (full write-up), `worklog.md` (dated log), plus topic notes |
| `data/<experiment>/` | Raw measurements, one directory per experiment |
| `harness/<experiment>/` | Scripts that produced the data, same names as `data/` |
| `patches/` | Kernel patches (`git format-patch` output) |
| `dts/` | Device tree changes |
| `tools/` | Helpers and agent prompts |

## Workflow

Push straight to `main`. No branches or PRs; there is no fixed divide between tasks.
See [AGENTS.md](AGENTS.md).
