import os
import re
import subprocess
import threading
import time
from flask import Flask, request

app = Flask(__name__)

WPA_CONF_PATH = "/etc/wpa_supplicant/wpa_supplicant-@WIFI_DEVICE@.conf"

HTML = """
<!doctype html>
<html>
<head><meta name="viewport" content="width=device-width, initial-scale=1"><title>Wi-Fi Setup</title></head>
<body>
  <h3>Configurar Wi-Fi (wpa_supplicant)</h3>
  <form method="POST" action="/connect">
    <label>SSID:</label><br>
    <input type="text" name="ssid" required><br><br>
    <label>Contraseña:</label><br>
    <input type="password" name="psk"><br><br>
    <button type="submit">Guardar y conectar</button>
  </form>
</body>
</html>
"""

def escape_wpa_str(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"')

def build_wpa_network_block(ssid: str, psk: str) -> str:
    esc_ssid = escape_wpa_str(ssid)
    esc_psk = escape_wpa_str(psk)
    return (
        "network={\n"
        f'    ssid="{esc_ssid}"\n'
        f'    psk="{esc_psk}"\n'
        "}\n"
    )

def write_wpa_config(ssid: str, psk: str) -> None:
    os.makedirs(os.path.dirname(WPA_CONF_PATH), exist_ok=True)
    header = "ctrl_interface=DIR=/var/run/wpa_supplicant\n\n"
    if os.path.exists(WPA_CONF_PATH):
        with open(WPA_CONF_PATH, "r", encoding="utf-8") as f:
            content = f.read()
        content = re.sub(r"network=\{\n.*?\n\}\n?", "", content, flags=re.DOTALL).strip()
        if "ctrl_interface=" not in content:
            content = header + (content + "\n\n" if content else "")
        else:
            content = content + "\n\n"
    else:
        content = header

    new_content = content + build_wpa_network_block(ssid, psk)
    tmp_path = f"{WPA_CONF_PATH}.tmp"
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(new_content)
    os.chmod(tmp_path, 0o600)
    os.replace(tmp_path, WPA_CONF_PATH)

def apply_wifi_wpa_supplicant(ssid: str, psk: str) -> None:
    time.sleep(2)
    write_wpa_config(ssid, psk)
    subprocess.run(["/bin/systemctl", "stop", "hostapd", "dnsmasq"], check=True)
    subprocess.run(["/sbin/ip", "addr", "flush", "dev", "wlan0"], check=True)
    subprocess.run(["/sbin/ip", "link", "set", "wlan0", "up"], check=True)
    subprocess.run(["/bin/systemctl", "restart", "wpa_supplicant@@WIFI_DEVICE@"], check=True)
    subprocess.run(["/bin/systemctl", "--no-block", "stop", "wifi-portal.service"], check=True)

@app.get("/")
def index():
    return HTML

@app.post("/connect")
def connect():
    ssid = request.form.get("ssid", "").strip()
    psk = request.form.get("psk", "")
    if not ssid:
        return "<p>SSID obligatorio.</p>", 400
    if not psk:
        return "<p>Contraseña obligatoria.</p>", 400
    threading.Thread(target=apply_wifi_wpa_supplicant, args=(ssid, psk), daemon=True).start()
    return "<p>Configuracion guardada en wpa_supplicant. Aplicando conexion Wi-Fi...</p>"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
