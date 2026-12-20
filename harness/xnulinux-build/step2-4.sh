#!/bin/sh
# From the host, in the running guest: step 2 (link the collection; needs ~/w/dvm/out/kc/kc27.bin from im4p.py),
# step 4's service for a 12 GiB guest (RAM 0x40000000-0x340000000: Linux 3G, 8156 MB carve-out at 0x100000000,
# ending 0x2FD800000, about 1 GB below the top of RAM), a reboot, and the two modules. Usage: step2-4.sh <workdir>
W=${1:?workdir}
S="ssh -i $W/guest_key -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR dev@127.0.0.1"
$S 'cd ~/w/xnulinux && XNU_ASSERTIONS=0 scripts/vm-xnu-rebuild.sh && LINUX_MEM=3G CARVE_BASE=0x100000000 scripts/vm-install-fki-service.sh'
$S 'sudo reboot'; sleep 30
until $S true 2>/dev/null; do sleep 5; done
$S 'cd ~/w/xnulinux && make -s -C /lib/modules/$(uname -r)/build M=$PWD/xnu-ko KBUILD_EXTRA_SYMBOLS=$PWD/fki-ko/Module.symvers modules; systemctl is-active xnulinux-fki; sudo dmesg | grep -a "fki:"'
