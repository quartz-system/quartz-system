QUARTZ_GNOME_DESKTOP_VERSION = 51.0
QUARTZ_GNOME_DESKTOP_SITE = https://download.gnome.org/sources/gnome-desktop/51
QUARTZ_GNOME_DESKTOP_SOURCE = gnome-desktop-$(QUARTZ_GNOME_DESKTOP_VERSION).tar.xz
QUARTZ_GNOME_DESKTOP_LICENSE = GPL-2.0+, LGPL-2.1+
QUARTZ_GNOME_DESKTOP_LICENSE_FILES = COPYING COPYING.LIB
QUARTZ_GNOME_DESKTOP_INSTALL_STAGING = YES
QUARTZ_GNOME_DESKTOP_DEPENDENCIES = host-gettext host-pkgconf fontconfig \
	gdk-pixbuf gobject-introspection quartz-gsettings libglib2 \
	libgtk4 libseccomp quartz-iso-codes udev xkeyboard-config
QUARTZ_GNOME_DESKTOP_CONF_OPTS = -Ddesktop_docs=false -Ddebug_tools=false \
	-Dintrospection=true -Dudev=enabled -Dsystemd=disabled \
	-Dgtk_doc=false -Dinstalled_tests=false -Dqr=disabled -Dlegacy_library=false

$(eval $(meson-package))
