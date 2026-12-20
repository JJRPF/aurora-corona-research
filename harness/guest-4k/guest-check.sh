#!/bin/sh
# Run inside the guest (no serials printed).
uname -r; getconf PAGESIZE; nproc; free -m | sed -n 2p
grep -m1 Features /proc/cpuinfo; grep -E 'CPU (implementer|part)' /proc/cpuinfo | sort | uniq -c
zcat /proc/config.gz 2>/dev/null | grep -E 'ARM64_(4K|16K|64K)_PAGES=y|ARM64_VA_BITS=|ARM64_PTR_AUTH|ARM64_LPA2|ARM64_PAN=' || grep -E 'ARM64_(4K|16K|64K)_PAGES=y|ARM64_VA_BITS=|ARM64_PTR_AUTH|ARM64_LPA2' /boot/config-$(uname -r)
dmesg | grep -i -E 'pointer auth|address authentication|generic authentication|VA|LPA2|PIE|CPU features|Detected' | head -20
