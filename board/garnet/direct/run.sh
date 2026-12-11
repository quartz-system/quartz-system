#!/bin/bash
set -eu
cd "${1:?Usage: run.sh BUILD_DIRECTORY}"
umask 077
exec qemu-system-x86_64 -machine q35 -cpu max -m 5120 -smp 5 \
  -kernel linux -initrd initramfs.gz \
  -append 'console=ttyS0 rdinit=/init loglevel=4' \
  -drive if=virtio,format=raw,readonly=on,file=base.squashfs \
  -drive if=virtio,format=raw,readonly=on,file=payload.img \
  -vga none -device virtio-vga -device virtio-tablet-pci -audiodev wav,id=audio,path=audio.wav -device intel-hda -device hda-duplex,audiodev=audio \
  -nic none -display none \
  -monitor unix:/tmp/quartz-direct-hmp.sock,server=on,wait=off -serial file:serial.log \
  -serial unix:/tmp/quartz-direct-shell.sock,server=on,wait=off -no-reboot
