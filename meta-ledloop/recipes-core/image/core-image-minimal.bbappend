require conf/include/ledloop-user-common.inc

inherit extrausers

EXTRA_USERS_PARAMS = " \
	groupadd -g 1011 users;\
	useradd \
	-u 1010 \
	--home ${LEDLOOP_USER_PATH} \
	--groups users \
	--user-group ${LEDLOOP_USER_NAME};\
"

mask_wpa_supplicant_wlan0() {
    rm -f ${IMAGE_ROOTFS}/lib/systemd/system/wpa_supplicant-nl80211@.service
}

ROOTFS_POSTPROCESS_COMMAND:raspberrypi0-2w-64 += "rm_wpa_supplicant_nl80211-wlan0;"
