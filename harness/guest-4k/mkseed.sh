#!/bin/sh
# Build the cloud-init seed (FAT, label cidata) and a throwaway ssh key for the guest. Usage: mkseed.sh <workdir>
set -eu
W=${1:?workdir}; mkdir -p "$W"; cd "$W"
[ -f guest_key ] || ssh-keygen -q -t ed25519 -N '' -C guest-throwaway -f guest_key
cat > user-data <<EOT
#cloud-config
hostname: xnuhost
users:
  - name: dev
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
    ssh_authorized_keys:
      - $(cat guest_key.pub)
ssh_pwauth: false
EOT
printf 'instance-id: gh2\nlocal-hostname: xnuhost\n' > meta-data
rm -f seed.img; truncate -s 4M seed.img; mkfs.vfat -n cidata seed.img >/dev/null
mcopy -i seed.img user-data meta-data ::
