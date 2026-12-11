# Direct-boot garnet GNOME test image

This fixture boots a staged GNOME payload with QEMU's kernel and initramfs
arguments. It layers the patched GNOME files and freshly built garnet and
quartz-core over the prepared base. All guest writes go to a RAM overlay.

Use an x86-64 host with the target kernel's modules installed, a C compiler,
make, Guile, cpio, gzip, xz, kmod, e2fsprogs, QEMU, and Python 3. Build the
patched GNOME stage from the source revisions in `patches/`. The stage must
contain the patched desktop services and their libraries, and the base must
contain the 12 preview gems, their launch and registration tools, PipeWire,
WirePlumber, and the audio group at GID 63. Build the session bus helper
from `../session-bus.c` against the same libquartz staged for the guest.
Provide a static BusyBox binary and a native `pw-cat` executable compatible
with the base. The exercised base and client use PipeWire 1.6.12.

From the quartz-system checkout, substitute your staged inputs:

```sh
bash board/garnet/direct/build.sh out/direct-smoke \
  /path/to/base.squashfs /path/to/staged-gnome /path/to/session-bus \
  /path/to/static-busybox /boot/vmlinuz-7.2.11-300.fc45.x86_64
(cd out/direct-smoke && sha256sum -c SHA256SUMS)
bash board/garnet/direct/run.sh out/direct-smoke
```

Use an unused output directory. The build records the four boot input
digests. The fixture includes a disposable account and a privileged
serial console. Run it locally and keep these test images out of releases.

## Checks

- Confirm `cat /proc/1/comm` reports `garnet`. At GDM, choose the
  disposable `quartz` account and use the fixture password in
  `configure-root`.
- Confirm the normal user's session has a Wayland socket and 12 registered
  gems. Launch Calculator via its registered entry from GNOME
  (`gtk-launch quartz-gem-org.gnome.calculator`).
- Run `/usr/libexec/quartz/play-test-tone` as the logged-in user. It opens
  the native PipeWire socket through `pw-cat`. QEMU records output from
  its emulated HDA codec into `audio.wav`.
- Log out and wait for GDM to return. From the test console, confirm that
  the former session's `wayland-0` and `wayland-0.lock` are absent.
  Log in again and confirm a new user scope and Wayland socket. Repeat
  playback to exercise policy and device acquisition after re-login.
- Request shutdown with `kill -TERM 1` from the guest test console.
  After QEMU exits, run
  `python3 board/garnet/direct/verify-audio.py out/direct-smoke/audio.wav`.
  A passing run contains the actual 440 Hz tone emitted by the guest.

For a headless run, `control.py hmp` sends QEMU monitor commands, including
`sendkey` and `screendump`. `control.py shell` sends commands to the
guest's diagnostic serial console. Run one guest at a time.
