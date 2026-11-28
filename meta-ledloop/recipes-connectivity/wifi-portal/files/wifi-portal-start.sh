#!/bin/sh
set -e

WPA_CONF="/etc/wpa_supplicant/wpa_supplicant-nl80211-wlan0.conf"

for attempt in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do
    # Do not wake up the portal if already associated by wpa_supplicant and has IPv4
    if /usr/sbin/wpa_cli -i wlan0 status 2>/dev/null | grep -q "^wpa_state=COMPLETED$"; then
        if /usr/sbin/ip -4 addr show dev wlan0 2>/dev/null | grep -q "inet "; then
            exit 0
        fi
    fi
    sleep 1
done

# Stop wpa_supplicant in wlan0 to cede the interface cleanly to hostapd
/usr/bin/systemctl stop wpa_supplicant@nl80211-wlan0 2>/dev/null || /usr/bin/systemctl stop wpa_supplicant 2>/dev/null || true

/usr/sbin/ip link set wlan0 down || true
/usr/sbin/ip addr flush dev wlan0 || true
/usr/sbin/ip addr add 192.168.4.1/24 dev wlan0
/usr/sbin/ip link set wlan0 up

/usr/bin/systemctl start dnsmasq hostapd
sleep 4
exec /usr/bin/python3 /usr/bin/wifi-portal-app.py
