#!/bin/sh
set -e

WPA_CONF="/etc/wpa_supplicant/wpa_supplicant-@WIFI_DEVICE@.conf"

for attempt in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do
    # Do not wake up the portal if already associated by wpa_supplicant and has IPv4
    if /sbin/ip -4 addr show dev wlan0 2>/dev/null | grep -q "inet "; then
        exit 0
    fi
    sleep 3
done

echo "No connected wifi. Starting provisioning cutive portal�"
# Stop wpa_supplicant in wlan0 to cede the interface cleanly to hostapd
/bin/systemctl stop wpa_supplicant@@WIFI_DEVICE@ 2>/dev/null || /bin/systemctl stop wpa_supplicant 2>/dev/null || true
/bin/systemctl stop nginx
/bin/systemctl stop ledloop

/usr/bin/nmcli device set wlan0 managed no

/sbin/ip link set wlan0 down
/sbin/ip addr flush dev wlan0
sleep 2

/sbin/ip addr add 192.168.4.1/24 dev wlan0
/sbin/ip link set wlan0 up
sleep 4

/bin/systemctl start dnsmasq hostapd
sleep 4
exec /usr/bin/python3 /usr/bin/wifi-portal-app.py
