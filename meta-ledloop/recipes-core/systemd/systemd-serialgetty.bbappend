do_install:append() {
    # Enable getty on ttyGS0
    install -d ${D}${sysconfdir}/systemd/system/getty.target.wants
    ln -sf ${systemd_system_unitdir}/serial-getty@.service \
        ${D}${sysconfdir}/systemd/system/getty.target.wants/serial-getty@ttyGS0.service
}

FILES:${PN} += "${sysconfdir}/systemd/system/getty.target.wants/serial-getty@ttyGS0.service"
