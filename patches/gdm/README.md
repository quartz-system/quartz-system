# GDM session registration

The patched GDM 51.1.1 worker registers a session through libquartz after
PAM opens it and asks quartz-core to end it during PAM teardown. It exports
`QUARTZ_SESSION_ID` and the core-verified `XDG_RUNTIME_DIR` for the launched
session. The runtime directory is private to the UID and lasts for this boot.
This ID identifies the session
and carries no authority to start or stop services on its own. The system
checks kernel peer credentials at the service socket.

With the quartz launcher enabled, the worker starts `gnome-greeter-shell`
or `gnome-desktop-shell` when GDM asks it to start the session. Each Shell
service depends on its session manager. PAM setup registers the scope and
sets the environment ahead of that request.
It passes the address of the garnet-supervised session bus to the GNOME
leader. The deployment must supply the named session services and their bus
dependency. A failure to start the declared service aborts the login
and runs the existing session cleanup.

The quartz Wayland launcher uses the supervised session bus for the
GNOME leader. GDM writes diagnostics to standard error for garnet
and quartz-core to collect.

Quartz-core owns the issued IDs for the lifetime of the boot. It checks
the UID and ID before asking garnet to start or stop services in an opaque
process scope. An ended ID cannot start new services.

With the quartz launcher enabled, the local display factory starts from
the declared seat0 and keeps the existing GPU readiness check. It skips
logind seat discovery, signals, and active-session lookups on that startup
path. The patched compositor obtains devices from seatd.

For greeter requests, GDM verifies the caller against the kernel session
of the greeter process it launched and the greeter's UID. The system bus
must supply ProcessFD so GDM can rule out PID reuse. For a logged-in
desktop, GDM uses quartz-core to resolve the caller's supervised process
scope and match it to a user display. Session switching still needs a
quartz provider, and other GDM paths still link libsystemd.

The quartz worker waits for its supervised scope to drain during logout.
On login, GDM ends the greeter scope and waits for it to drain before
requesting the user session. It aborts the handoff if the scope fails to
drain. The graphical service graph declares both compositor roles.
quartz-core switches the seatd owner between these sessions, and GDM
retries for up to five seconds if the previous broker is still stopping.

The quartz build installs explicit PAM profiles for the greeter and
password login. Provision a locked, non-login gdm-greeter account in the
image along with the configured GDM group. The launcher uses the static
account path so it can resolve that account through normal NSS without
systemd userdb. This single-seat profile uses the regular greeter and
password authentication. This series alone does not provide a bootable
greeter.
See the [GNOME Session integration notes](../gnome-session/README.md)
for the graphical boot acceptance test.
