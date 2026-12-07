# quartz repository layout

| Organization | What belongs there |
|---|---|
| [quartz-os-org](https://github.com/quartz-os-org) | The project index, public documentation, gem tooling, and vein. |
| [quartz-system](https://github.com/quartz-system) | Quartz-owned base components and system tooling, including the reference build, installer, and subsystem adapters. |
| [quartz-os-upstream](https://github.com/quartz-os-upstream) | Mirrors of upstream projects. The reference build records the exact upstream revision and applies the quartz patches here. |
| [quartz-os-gems](https://github.com/quartz-os-gems) | Gem packaging recipes for both the official GNOME suite and community apps. Lode publishes the release metadata and serves one catalog with both flags. |

The [repository map](repository-layout.tsv) records current locations.
Assembly profiles decide what ships in the base,
the installer, or as a gem. The origin of a source tree and where its
binary ships are independent. GNOME Shell is upstream source that ships
in the reference base. The GNOME Calculator source mirror belongs
upstream, and its gem packaging belongs in quartz-os-gems.

## Release builds

The reference build continues to run from quartz-system. Its release lock
should pin the exact base component revisions, upstream revisions,
patch checksums, and build inputs. Keep stable component keys in the
lock and resolve repository locations separately. A Git migration can
then change the source location without selecting a different revision.

Use the same pinned inputs to build and stage the system packages,
assemble the base, and build the installer. Gem recipes use their own
pinned source and build inputs. In particular, the GCC mirror and GCC gem
recipe are separate repositories. A recipe existing in quartz-os-gems
does not publish a gem. Publication still requires a release record in
lode with its flag, version, checksum, and download locations.

## Migration record

The GitHub migration moved 14 upstream mirrors to
`quartz-os-upstream` and 15 base and system repositories to
`quartz-system`. Use the current organization names in build recipes,
documentation, and local Git remotes. The GNOME preview ISO and
checksum are attached to the release in the new reference build repo.

The next packaging work is to publish recipes in `quartz-os-gems`.
Start with GCC and one preinstalled GNOME app to verify both lode flags.
Keep the existing catalog and app identities when changing recipe
locations.
