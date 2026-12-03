HOSTAPD_PKGDIR_2=$(BR2_EXTERNAL_TRAINING_PATH)/package/hostapd
define HOSTAPD_CONF_INSTALL
	$(INSTALL) -m 644 -D $(HOSTAPD_PKGDIR_2)/hostapd.conf $(TARGET_DIR)/etc/hostapd.conf
	$(INSTALL) -m 644 -D $(HOSTAPD_PKGDIR_2)/hostapd.wpa_psk $(TARGET_DIR)/etc/hostapd.wpa_psk
	$(INSTALL) -m 755 -D $(HOSTAPD_PKGDIR_2)/hostapd.sh $(TARGET_DIR)/etc/init.d/hostapd.sh
endef

HOSTAPD_POST_INSTALL_TARGET_HOOKS+=HOSTAPD_CONF_INSTALL

define HOSTAPD_INSTALL_INIT_SYSV
	ln -snf hostapd.sh $(TARGET_DIR)/etc/init.d/S80hostapd
endef
