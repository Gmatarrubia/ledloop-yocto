SUMMARY = "Wi-Fi captive portal provisioning service using NetworkManager"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit systemd

SRC_URI = " \
    file://wifi-portal-app.py \
    file://captive.conf \
    file://wifi-portal.service \
    file://wifi-portal-start.sh \
"

S = "${UNPACKDIR}"

SYSTEMD_PACKAGES = "${PN}"
SYSTEMD_SERVICE:${PN} = "wifi-portal.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

RDEPENDS:${PN} += " \
    bash \
    networkmanager \
    hostapd \
    dnsmasq \
    python3-core \
    python3-flask \
"

WIFI_DEVICE = "wlan0"
WIFI_DEVICE:raspberrypi0-wifi = "nl80211-wlan0"

do_install() {
    install -d ${D}${bindir}
    install -m 0644 ${WORKDIR}/wifi-portal-app.py ${D}${bindir}/wifi-portal-app.py
    install -m 0755 ${WORKDIR}/wifi-portal-start.sh ${D}${bindir}/wifi-portal-start.sh

    # Set the correct Wi-Fi device name based on the machine
    sed -i "s|@WIFI_DEVICE@|${WIFI_DEVICE}|g" ${D}${bindir}/wifi-portal-app.py
    sed -i "s|@WIFI_DEVICE@|${WIFI_DEVICE}|g" ${D}${bindir}/wifi-portal-start.sh

    install -d ${D}${sysconfdir}/dnsmasq.d
    install -m 0644 ${WORKDIR}/captive.conf ${D}${sysconfdir}/dnsmasq.d/captive.conf

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${WORKDIR}/wifi-portal.service ${D}${systemd_system_unitdir}/wifi-portal.service

    install -d ${D}${sysconfdir}/systemd/system/multi-user.target.wants/
    ln -s ${systemd_unitdir}/system/wifi-portal.service ${D}${sysconfdir}/systemd/system/multi-user.target.wants/wifi-portal.service
}

FILES:${PN} += " \
    ${bindir}/wifi-portal-app.py \
    ${bindir}/wifi-portal-start.sh \
    ${sysconfdir}/dnsmasq.d/captive.conf \
    ${systemd_system_unitdir}/wifi-portal.service \
    ${sysconfdir}/systemd/system/multi-user.target.wants/ \
"
