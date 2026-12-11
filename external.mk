# Build definitions for quartz packages outside Buildroot.
include $(sort $(wildcard $(BR2_EXTERNAL_QUARTZ_PATH)/package/*/*.mk))
