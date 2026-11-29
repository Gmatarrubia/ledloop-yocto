FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SYSTEMD_AUTO_ENABLE = "enable"

MACHINE_CONFIG=""
MACHINE_CONFIG:aspberrypi0-wifi = "wpa-supplicant-rpizw.inc"
MACHINE_CONFIG:raspberrypi0-2w-64 = "wpa-supplicant-rpiz2w.inc"

FILES:${PN} += "/settings/*"

do_install:append:raspberrypi0-2w-64() {
    install -d ${D}${sysconfdir}/systemd/system/multi-user.target.wants/
    ln -s ${systemd_unitdir}/system/wpa_supplicant@.service ${D}${sysconfdir}/systemd/system/multi-user.target.wants/wpa_supplicant@wlan0.service
    ln -sf /dev/null ${D}${sysconfdir}/systemd/system/wpa_supplicant@nl80211-wlan0.service
}

do_install:append:raspberrypi0-wifi() {
    install -d ${D}${sysconfdir}/systemd/system/multi-user.target.wants/
    ln -s ${systemd_unitdir}/system/wpa_supplicant@.service ${D}${sysconfdir}/systemd/system/multi-user.target.wants/wpa_supplicant-nl80211@wlan0.service
}
