QUARTZ_WIREPLUMBER_VERSION = 0.5.19
QUARTZ_WIREPLUMBER_SITE = $(call github,quartz-os-upstream,wireplumber,$(QUARTZ_WIREPLUMBER_VERSION))
QUARTZ_WIREPLUMBER_SOURCE = wireplumber-$(QUARTZ_WIREPLUMBER_VERSION).tar.gz
QUARTZ_WIREPLUMBER_LICENSE = MIT
QUARTZ_WIREPLUMBER_LICENSE_FILES = LICENSE
QUARTZ_WIREPLUMBER_DEPENDENCIES = host-pkgconf libglib2 lua pipewire
QUARTZ_WIREPLUMBER_CONF_OPTS = -Dsystem-lua=true -Dsystemd=disabled \
	-Delogind=disabled -Dintrospection=disabled -Ddoc=disabled -Dtests=false

$(eval $(meson-package))
