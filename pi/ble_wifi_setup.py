"""Runs on the Raspberry Pi. Lets the iPad set the Pi's Wi-Fi over Bluetooth.

Setup (once):   sudo apt install python3-bluezero network-manager
Run:            sudo python3 ble_wifi_setup.py 12345     (12345 = robot ID)

The iPad writes {"ssid": "...", "password": "..."} to the Wi-Fi characteristic.
The Pi joins that Wi-Fi and reports its status on the status characteristic:
    idle | connecting | connected:<ip> | failed
"""
import json
import subprocess
import sys
import threading

from bluezero import adapter, peripheral

SERVICE_UUID = "6d6f6e69-0001-4000-8000-526f626f7400"
WIFI_UUID = "6d6f6e69-0002-4000-8000-526f626f7400"
STATUS_UUID = "6d6f6e69-0003-4000-8000-526f626f7400"

robot_id = sys.argv[1] if len(sys.argv) > 1 else "12345"
status = "idle"


def join_wifi(ssid, password):
    global status
    status = "connecting"
    command = ["nmcli", "device", "wifi", "connect", ssid]
    if password:
        command += ["password", password]
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode != 0:
        print("Wi-Fi failed:", result.stderr.strip())
        status = "failed"
        return
    ip = subprocess.run(["hostname", "-I"], capture_output=True, text=True)
    status = "connected:" + ip.stdout.split()[0]
    print("Joined", ssid, "->", status)


def on_wifi_write(value, options):
    try:
        data = json.loads(bytes(value).decode("utf-8"))
        # join in a thread so the Bluetooth write returns right away
        threading.Thread(
            target=join_wifi, args=(data["ssid"], data.get("password", ""))
        ).start()
    except (ValueError, KeyError):
        global status
        status = "failed"


def on_status_read():
    return list(status.encode("utf-8"))


ble = peripheral.Peripheral(
    list(adapter.Adapter.available())[0].address,
    local_name="M-" + robot_id,  # short on purpose: BLE adverts are tiny
)
ble.add_service(srv_id=1, uuid=SERVICE_UUID, primary=True)
ble.add_characteristic(
    srv_id=1, chr_id=1, uuid=WIFI_UUID, value=[], notifying=False,
    flags=["write"], write_callback=on_wifi_write,
)
ble.add_characteristic(
    srv_id=1, chr_id=2, uuid=STATUS_UUID, value=[], notifying=False,
    flags=["read"], read_callback=on_status_read,
)
print("Advertising as M-" + robot_id)
ble.publish()
