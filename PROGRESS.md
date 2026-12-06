# quartz development progress

Updated 6 December 2026. These are rough estimates toward the first official installable x86-64 GNOME release. They reflect implementation, integration, and verification. Each percentage applies to its own section.

The shared core is mica, the public C service interfaces and client libraries, and the specifications and SDK that let developers target them. The Linux kernel, garnet, and GNOME are parts of the OS deployment. Gems and Scheme are essential parts of quartz that sit outside the shared core.

| Section | Progress | Current state |
|---|---:|---|
| Shared core | 20% | libquartz has working session, logging, and registration interfaces. Mica is stubbed in the demo. The public ABI, behavior guarantees, and SDK are still taking shape. |
| System services | 45% | quartz-core registers sessions, creates runtime directories, hands off the graphical seat, and serves boot logs. Resource APIs and authorization need more work. |
| Boot, supervision, and logging | 75% | The visible GNOME guest booted with garnet as PID 1. GDM diagnostics were readable through libquartz without starting the system-wide systemd manager or journald. Desktop logout and shutdown still need verification. |
| Reference desktop and hardware | 60% | GDM password login reached GNOME on Wayland in a separately staged x86-64 QEMU guest. The repeatable image build and physical hardware validation are still open. |
| Security | 20% | Corundum has policy and file-grant code. App confinement, service enforcement, and the shared GUI and CLI permission workflow still need end-to-end verification. |
| Native tools and configuration | 55% | All 61 planned agate commands passed smoke tests. The TinyScheme shell has a demo workflow. Full machine configuration still needs integration. |
| Application distribution | 65% | The GDM test image bundles all 12 core gems. The preview documents how to install GCC from vein. A registered gem launch still needs testing on the GDM image. Repository trust and attaching or detaching update sources need more work. |
| Atomic base and system packages | 35% | The Btrfs prototype demonstrated switching base deployments and rolling back. The separate system repository client and coordinated deployment workflow are pending. |
| Installation | 30% | Slate has a guided installer prototype. The full flow still needs verification, from choosing and preparing a disk through booting the installation and creating the first user. |
| Offline recovery | 20% | Base rollback has been demonstrated. The local recovery service, app rollback, and shared GUI and CLI recovery workflows remain open. |
| Optional subsystems | 10% | The design calls for side-by-side versions of Wine, Proton, Waydroid, and Bash runtimes. Runtime selection, confinement, and writable-state handling still need integration. |
| Release engineering and compatibility | 20% | Preview images and smoke tests exist. The official image needs a repeatable build and release checks. Cross-release compatibility testing is deferred until quartz is nearly complete. |

The next desktop milestone is a repeatable garnet image that boots to GDM, accepts a password login, and launches an installed gem. Verify clean logout and shutdown on that same image. For the shared core, the next milestone is a native C program that runs against a small, documented ABI without requiring a gem or Scheme.
