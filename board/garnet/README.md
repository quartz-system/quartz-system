# garnet live boot

The [direct QEMU fixture](direct/README.md) assembles the staged GNOME
payload and exercises login, logout, and native audio.

Pass `--garnet` to `build-gnome-iso.sh` with a prepared GNOME release
for garnet. Its root filesystem must contain `/usr/sbin/garnet`,
`/usr/libexec/quartz-core`, and `/etc/quartz/services.tsv` compiled
from `gnome-services.scm` with garnet's `compile-manifest.scm`.
The current Fedora preview is a separate profile.

GNOME can ship its upstream systemd libraries and integration files.
The garnet profile starts the system through garnet and serves boot
logs through quartz-core and libquartz. Use
`python3 board/garnet/audit-garnet-root.py ROOT` to inventory systemd
references when diagnosing GNOME integration.

The garnet initramfs mounts cgroup v2 and passes control to garnet at
PID 1 with the supplied quartz-core and manifest paths. The handoff
has booted a minimal QEMU guest. That guest verified PID 1 and the
cgroup mount from a service launched by garnet.

Before calling the GNOME image ready, boot it with a visible display.
Verify the greeter, password login, keyboard and mouse, a registered
gem launch, logout, and shutdown. In that same boot, verify garnet
is PID 1 and starts the system services. Read the boot log through
`quartz-logs` and verify it contains garnet service output, including
the GDM startup record. Boot and log collection must work without
starting the system-wide systemd manager or journald.

The patch system has pinned `dbus` and `seatd` recipes for this profile.
Install the rebuilt D-Bus daemon and configuration with a
`messagebus` service account. Install `session-bus.c` as
`/usr/libexec/quartz/session-bus` after building it against libquartz. The garnet ISO builder installs the `session-env` adapter, which sets
desktop environment variables for session services. Garnet passes only
the opaque process scope. The GNOME manifest starts the native system
bus and passes session bus startup
through the same helper. The system bus was tested in an isolated
container for readiness and the process credentials GDM needs.

The manifest starts `/usr/sbin/gdm` after the system bus reports ready.
Install the patched GDM with its system bus policy, quartz PAM profiles,
and locked `gdm-greeter` account with a private home. Start device
enumeration before GDM so it can discover the DRM device. The QEMU
test guest used eudev for that step. GDM owns login and session creation.
Its launch status in garnet reports that the daemon executed. A visible
greeter is a separate boot check.

## Graphical seat

quartz-core assigns the single graphical seat to a registered session.
When the session changes, quartz-core waits for the old scope to drain
and for garnet to stop seatd before recording the new owner. Starting
the compositor then brings up a fresh seatd through its service
dependency. Restarting the broker closes its previous client connections.

The compositor launcher waits for `/run/seatd.sock` with the active
session's UID, the root group, and no permissions for other users.
Processes running as that UID can access the socket, so gem sandboxes
must keep it outside their filesystem view.

## Demo apps

Every GNOME live demo includes all applications listed in
`board/gnome/core-gems.tsv`. The ISO builder validates the payloads. The
desktop wrapper seeds the user once and projects registered gems into
the GNOME app grid before starting the session. GCC stays available
from vein.
