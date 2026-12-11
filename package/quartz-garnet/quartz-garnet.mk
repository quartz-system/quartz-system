QUARTZ_GARNET_VERSION = workspace
QUARTZ_GARNET_SITE = $(BR2_EXTERNAL_QUARTZ_PATH)/../garnet
QUARTZ_GARNET_SITE_METHOD = local
QUARTZ_GARNET_INSTALL_STAGING = YES

QUARTZ_GARNET_LIBQUARTZ = $(BR2_EXTERNAL_QUARTZ_PATH)/../libquartz
QUARTZ_GARNET_BOARD = $(BR2_EXTERNAL_QUARTZ_PATH)/board/garnet

define QUARTZ_GARNET_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) $(TARGET_CONFIGURE_OPTS) -C $(@D) \
		BUILD=$(@D)/quartz-build \
		CORE=$(BR2_EXTERNAL_QUARTZ_PATH)/../quartz-core \
		LIB=$(QUARTZ_GARNET_LIBQUARTZ) \
		SECURITY=$(BR2_EXTERNAL_QUARTZ_PATH)/../quartz-security \
		all $(@D)/quartz-build/quartz-core
	$(TARGET_MAKE_ENV) $(MAKE) $(TARGET_CONFIGURE_OPTS) -C $(QUARTZ_GARNET_LIBQUARTZ) \
		BUILD=$(@D)/libquartz-build all
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-I$(QUARTZ_GARNET_LIBQUARTZ) -L$(@D)/libquartz-build \
		-o $(@D)/quartz-build/session-bus $(QUARTZ_GARNET_BOARD)/session-bus.c -lquartz
endef

define QUARTZ_GARNET_INSTALL_STAGING_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) $(TARGET_CONFIGURE_OPTS) -C $(QUARTZ_GARNET_LIBQUARTZ) \
		BUILD=$(@D)/libquartz-build DESTDIR=$(STAGING_DIR) PREFIX=/usr install
endef

define QUARTZ_GARNET_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/quartz-build/garnet \
		$(TARGET_DIR)/usr/sbin/garnet
	$(INSTALL) -D -m 0755 $(@D)/quartz-build/quartz-core \
		$(TARGET_DIR)/usr/libexec/quartz-core
	$(INSTALL) -D -m 0755 $(@D)/libquartz-build/libquartz.so.0 \
		$(TARGET_DIR)/usr/lib/libquartz.so.0
	$(INSTALL) -D -m 0755 $(@D)/libquartz-build/quartz-logs \
		$(TARGET_DIR)/usr/bin/quartz-logs
	$(INSTALL) -D -m 0755 $(@D)/quartz-build/session-bus \
		$(TARGET_DIR)/usr/libexec/quartz/session-bus
endef

$(eval $(generic-package))
