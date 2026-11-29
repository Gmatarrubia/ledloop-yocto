FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://hostapd.conf"

do_install:append () {
    # Replace the default hostapd.conf with our custom one
    install -m 0644 ${WORKDIR}/hostapd.conf ${D}${sysconfdir}
}
