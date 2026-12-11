#!/usr/bin/bash
set -eu
if [ "$#" -ne 6 ]; then
  echo "Usage: $0 OUTPUT BASE_SQUASHFS STAGED_GNOME NATIVE_SESSION_BUS STATIC_BUSYBOX KERNEL" >&2
  exit 2
fi
fixture=$(cd "$(dirname "$0")" && pwd)
board=$(dirname "$fixture")
workspace=$(cd "$board/../../.." && pwd)
output=$(realpath -m "$1")
base=$(realpath "$2")
desktop=$(realpath "$3")
session_bus=$(realpath "$4")
busybox=$(realpath "$5")
kernel=$(realpath "$6")
version=${kernel##*/vmlinuz-}
test -d "/usr/lib/modules/$version"
mkdir "$output"
cd "$output"
mkdir -p early/{bin,dev,proc,sys,run,base,staging,newroot} staging media
install -m0755 "$fixture/init" early/init
install -m0755 "$busybox" early/bin/busybox
make -C "$workspace/garnet" BUILD="$output/native" all "$output/native/quartz-core"
for mod in squashfs overlay; do
  while read -r action path ignored; do
    if [ "$action" = insmod ]; then
      xz -dc "$path" > "early/$(basename "$path" .xz)"
    fi
  done < <(modprobe --show-depends -S "$version" "$mod")
done
cp -a "$desktop/." staging/
install -Dm0755 "$output/native/garnet" staging/usr/bin/garnet
install -Dm0755 "$output/native/quartz-core" staging/usr/libexec/quartz-core
install -Dm0755 "$session_bus" staging/usr/libexec/quartz/session-bus
for name in seat-broker session-env desktop-session shell-session; do
  install -Dm0755 "$board/$name" "staging/usr/libexec/quartz/$name"
done
# Keep copying preview bundles out of GDM's session registration window.
sed -i '/^    \/usr\/libexec\/quartz-seed-gems$/,+1c\    ( /usr/libexec/quartz-seed-gems \&\& /usr/bin/quartz-gnome-gem-registry ) \&' \
  staging/usr/libexec/quartz/desktop-session
for name in start-device-manager start-gdm start-accounts; do
  install -Dm0755 "$fixture/$name" "staging/usr/libexec/quartz/$name"
done
install -Dm0755 "$fixture/play-test-tone" staging/usr/libexec/quartz/play-test-tone
install -Dm0755 "$fixture/test-console" staging/usr/libexec/quartz/direct-console
install -Dm0755 "$fixture/configure-root" staging/usr-configure
install -Dm0755 "$(command -v pw-cat)" staging/usr/bin/pw-cat
cp "$board/../gnome/core-gems.tsv" staging/usr/share/quartz-core-gems.tsv
sed -e 's|(exec "/usr/sbin/gdm")|(exec "/usr/libexec/quartz/start-gdm")|' \
    -e 's/(requires ("system-bus"))/(requires ("system-bus" "devices" "accounts-service"))/' \
    "$board/gnome-services.scm" > services.scm
cat >> services.scm <<'SCM'
(service
  (id "devices") (scope system) (uid 0) (gid 0) (mode auto)
  (ready exec) (start-ms 5000) (stop-ms 1000) (retries 0) (window-ms 60000)
  (requires ()) (exec "/usr/libexec/quartz/start-device-manager") (args ()))
(service
  (id "polkit") (scope system) (uid 0) (gid 0) (mode auto)
  (ready exec) (start-ms 5000) (stop-ms 1000) (retries 1) (window-ms 60000)
  (requires ("system-bus")) (exec "/usr/lib/polkit-1/polkitd") (args ("--no-debug")))
(service
  (id "accounts-service") (scope system) (uid 0) (gid 0) (mode auto)
  (ready exec) (start-ms 5000) (stop-ms 1000) (retries 1) (window-ms 60000)
  (requires ("system-bus" "polkit")) (exec "/usr/libexec/quartz/start-accounts") (args ()))
(service
  (id "test-console") (scope system) (uid 0) (gid 0) (mode auto)
  (ready exec) (start-ms 5000) (stop-ms 1000) (retries 0) (window-ms 60000)
  (requires ()) (exec "/usr/libexec/quartz/direct-console") (args ()))
SCM
mkdir -p staging/etc/quartz
"${GUILE:-guile}" --no-auto-compile "$workspace/garnet/compile-manifest.scm" \
    services.scm > staging/etc/quartz/services.tsv
"$output/native/garnet" --check staging/etc/quartz/services.tsv
mkdir -p "staging/usr/lib/modules/$version/kernel"
# Include the HDA controller, codecs and ALSA dependencies for the test VM.
cp -a "/usr/lib/modules/$version/kernel/sound" "staging/usr/lib/modules/$version/kernel/"
while read -r action path ignored; do
  if [ "$action" = insmod ]; then
    install -Dm0644 "$path" "staging/usr/lib/modules/${path#*/lib/modules/}"
  fi
done < <(modprobe --show-depends -S "$version" virtio_gpu)
for name in modules.order modules.builtin modules.builtin.modinfo; do
  install -Dm0644 "/usr/lib/modules/$version/$name" "staging/usr/lib/modules/$version/$name"
done
tar -C staging --owner=0 --group=0 -cf payload.tar .
truncate -s 512M payload.img
cp payload.tar media/payload.tar
mke2fs -q -F -t ext4 -d media payload.img
(cd early && find . -print0 | cpio --null --quiet -o -H newc | gzip -n) > initramfs.gz

cp --reflink=auto "$base" base.squashfs
cp "$kernel" linux
sha256sum linux initramfs.gz base.squashfs payload.img > SHA256SUMS
