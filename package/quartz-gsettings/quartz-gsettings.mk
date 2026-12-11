QUARTZ_GSETTINGS_VERSION = 51.0
QUARTZ_GSETTINGS_SITE = https://download.gnome.org/sources/gsettings-desktop-schemas/51
QUARTZ_GSETTINGS_SOURCE = gsettings-desktop-schemas-$(QUARTZ_GSETTINGS_VERSION).tar.xz
QUARTZ_GSETTINGS_LICENSE = LGPL-2.1+
QUARTZ_GSETTINGS_LICENSE_FILES = COPYING
QUARTZ_GSETTINGS_INSTALL_STAGING = YES
QUARTZ_GSETTINGS_DEPENDENCIES = host-gettext host-pkgconf libglib2 gobject-introspection
QUARTZ_GSETTINGS_CONF_OPTS = -Dintrospection=true

$(eval $(meson-package))
