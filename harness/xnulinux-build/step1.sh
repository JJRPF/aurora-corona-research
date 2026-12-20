#!/bin/sh
# Run from the host: clone xnulinux at a pinned revision in the guest and run its step 1 (vm-xnu-build.sh).
# Usage: step1.sh <workdir with guest_key>. Log stays in the guest (~/build-step1.log); copy a summary with summary.sh.
W=${1:?workdir}
S="ssh -i $W/guest_key -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR dev@127.0.0.1"
$S 'mkdir -p ~/w && cd ~/w && [ -d xnulinux ] || git clone -q https://github.com/AFK-surf/xnulinux
cd xnulinux && git checkout -q e5dd545f0ff7456d614d237709841d855dbf0a63 && (nohup scripts/vm-xnu-build.sh > ~/build-step1.log 2>&1 &)'
