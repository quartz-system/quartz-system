QUARTZ_LIBEI_VERSION = 1.6.0
QUARTZ_LIBEI_SITE = https://gitlab.freedesktop.org/libinput/libei/-/archive/$(QUARTZ_LIBEI_VERSION)
QUARTZ_LIBEI_SOURCE = libei-$(QUARTZ_LIBEI_VERSION).tar.gz
QUARTZ_LIBEI_LICENSE = MIT
QUARTZ_LIBEI_LICENSE_FILES = COPYING
QUARTZ_LIBEI_INSTALL_STAGING = YES
QUARTZ_LIBEI_DEPENDENCIES = host-pkgconf host-python-jinja2 libevdev
QUARTZ_LIBEI_CONF_OPTS = -Dtests=disabled -Dliboeffis=disabled \
	-Dlibei=enabled -Dlibeis=enabled

ifeq ($(BR2_PACKAGE_LIBXKBCOMMON),y)
QUARTZ_LIBEI_DEPENDENCIES += libxkbcommon
endif

$(eval $(meson-package))
