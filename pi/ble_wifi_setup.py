#!/usr/bin/env python3
"""Runs on the Raspberry Pi. Lets the iPad set the Pi's Wi-Fi over Bluetooth.

Setup (once):   sudo pip3 install bluezero          (BlueZ, dbus and gi are already on the Pi)
Run:            sudo python3 ble_wifi_setup.py 12345     (12345 = robot ID)
                (installed as the systemd service moni-ble: starts at boot)

The iPad writes {"id": "12345", "ssid": "...", "password": "..."} to the Wi-Fi characteristic.
The Pi joins that Wi-Fi only if "id" is this robot's ID, and reports its status on the status characteristic:
    idle | connecting | connected:<ip> | failed | wrong_id
The networks characteristic (read) lists the Wi-Fi networks the Pi can see: [{"ssid": "...", "dbm": -55, "lock": true}]

8 Dec (b): shows up as just "MONI" - the ID is no longer in the name. The app must PROVE the ID first:
    write {"id": "12345"} to the ID characteristic -> status "verified" (or "wrong_id"). Until then the network
    list reads [] and Wi-Fi requests are refused. 5 wrong IDs -> status "locked" for 60 s (no guessing).
    "verified" lasts 10 minutes.
8 Dec: shows up as MONI-<id> (adapter alias, was the host name "raspberrypi"); robot ID check; network list.
Started only while the Pi has no Wi-Fi (moni-ble-gate.service). Connect from an app (CoreBluetooth on iOS),
NOT from the phone's Bluetooth settings - there is no pairing, so iOS Settings says "Pairing unsuccessful".

1 Dec 2026, adapted to this Pi: its Wi-Fi is run by netplan + systemd-networkd + wpa_supplicant, and
NetworkManager does NOT manage wlan0 (nmcli would answer "device is strictly unmanaged"). So the network is added
to the running wpa_supplicant with wpa_cli (switches at once, no restart), and saved to
/etc/netplan/62-app-wifi.yaml so it is still known after a reboot. The laptop hotspot (PiLaptop) stays configured:
if the new Wi-Fi cannot be joined, the Pi goes back to the previous one.
"""
import json
import os
import subprocess
import sys
import threading
import time

from bluezero import adapter, peripheral

SERVICE_UUID = "6d6f6e69-0001-4000-8000-526f626f7400"
WIFI_UUID = "6d6f6e69-0002-4000-8000-526f626f7400"
STATUS_UUID = "6d6f6e69-0003-4000-8000-526f626f7400"
NETS_UUID = "6d6f6e69-0004-4000-8000-526f626f7400"
ID_UUID = "6d6f6e69-0005-4000-8000-526f626f7400"
VERIFY_SECONDS = 600       # a correct ID unlocks the list + join for 10 min
MAX_TRIES, LOCK_SECONDS = 5, 60
IFACE = "wlan0"
NETPLAN_FILE = "/etc/netplan/62-app-wifi.yaml"
JOIN_TIMEOUT = 30          # s to associate with the new network
DHCP_TIMEOUT = 20          # s to get an address on it

robot_id = sys.argv[1] if len(sys.argv) > 1 else "12345"
status = "idle"
busy = threading.Lock()
auth = {"until": 0.0, "bad": 0, "locked_until": 0.0}


def verified():
    return time.time() < auth["until"]


def check_id(value):
    """True if value is this robot's ID. Counts wrong tries; after 5, everything is refused for 60 s."""
    global status
    if time.time() < auth["locked_until"]:
        status = "locked"
        return False
    if str(value).strip() == robot_id:
        auth["bad"] = 0; auth["until"] = time.time() + VERIFY_SECONDS
        return True
    auth["bad"] += 1
    if auth["bad"] >= MAX_TRIES:
        auth["bad"] = 0; auth["locked_until"] = time.time() + LOCK_SECONDS
        status = "locked"
    else:
        status = "wrong_id"
    print("wrong robot ID tried:", value, flush=True)
    return False


def wpa(*args):
    r = subprocess.run(["wpa_cli", "-i", IFACE, *args], capture_output=True, text=True, timeout=10)
    return r.stdout.strip()


def wpa_status():
    out = {}
    for line in wpa("status").splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            out[k] = v
    return out


def dynamic_ips():
    """IPv4 addresses on wlan0 that came from DHCP (the fixed 192.168.137.50 is not one of them)."""
    out = subprocess.run(["ip", "-4", "-o", "addr", "show", IFACE], capture_output=True, text=True).stdout
    return [line.split()[3].split("/")[0] for line in out.splitlines() if "dynamic" in line]


def find_network(ssid):
    for line in wpa("list_networks").splitlines()[1:]:
        f = line.split("\t")
        if len(f) >= 2 and f[1] == ssid:
            return f[0]
    return None


def save_netplan(ssid, password):
    """Remember the network for the next boot (merged with the other netplan files; nothing is applied now)."""
    import yaml
    try:
        cfg = yaml.safe_load(open(NETPLAN_FILE)) or {}
    except OSError:
        cfg = {}
    aps = cfg.setdefault("network", {"version": 2}).setdefault("wifis", {}).setdefault(IFACE, {}) \
        .setdefault("access-points", {})
    cfg["network"]["version"] = 2
    cfg["network"]["renderer"] = "networkd"
    cfg["network"]["wifis"][IFACE].setdefault("dhcp4", True)
    cfg["network"]["wifis"][IFACE].setdefault("optional", True)
    aps[ssid] = {"password": password} if password else {}
    tmp = NETPLAN_FILE + ".tmp"
    with open(tmp, "w") as f:
        yaml.safe_dump(cfg, f, default_flow_style=False)
    os.chmod(tmp, 0o600)
    os.replace(tmp, NETPLAN_FILE)


def join_wifi(ssid, password):
    global status
    if not busy.acquire(blocking=False):
        return                                   # a join is already running
    try:
        status = "connecting"
        before = wpa_status()
        old_id, old_ips = before.get("id"), set(dynamic_ips())
        if before.get("ssid") == ssid and before.get("wpa_state") == "COMPLETED" and old_ips:
            status = "connected:" + sorted(old_ips)[0]       # already on it
            print("Already on", ssid, "->", status, flush=True)
            return
        nid = find_network(ssid)
        added = nid is None
        if added:
            nid = wpa("add_network").splitlines()[-1]
            wpa("set_network", nid, "ssid", ssid.encode().hex())          # hex: any characters are fine
            wpa("set_network", nid, "scan_ssid", "1")                     # hidden networks too
            if password:
                wpa("set_network", nid, "psk", '"' + password + '"')
            else:
                wpa("set_network", nid, "key_mgmt", "NONE")
        wpa("select_network", nid)               # switch now (others are disabled until we enable them again)
        t0 = time.time()
        ok = False
        while time.time() - t0 < JOIN_TIMEOUT:
            time.sleep(1)
            st = wpa_status()
            if st.get("wpa_state") == "COMPLETED" and st.get("ssid") == ssid:
                ok = True
                break
        if not ok:
            print("Wi-Fi failed: could not join", ssid, flush=True)
            if added:
                wpa("remove_network", nid)
            wpa("enable_network", "all")         # back to the hotspot / previous network
            if old_id is not None:
                wpa("reassociate")
            status = "failed"
            return
        wpa("enable_network", "all")             # keep the hotspot as a fallback for later
        subprocess.run(["networkctl", "renew", IFACE], capture_output=True)
        ip = None
        t0 = time.time()
        while time.time() - t0 < DHCP_TIMEOUT and ip is None:
            time.sleep(1)
            ips = dynamic_ips()
            new = [a for a in ips if a not in old_ips]
            if new:
                ip = new[0]
            elif ips and time.time() - t0 > 8:
                ip = ips[0]                      # same subnet as before
        if ip is None:
            print("Wi-Fi joined", ssid, "but no address from DHCP", flush=True)
            status = "failed"
            return
        if added:
            wpa("save_config")                   # harmless if the netplan config is read-only
        try:
            save_netplan(ssid, password)
        except Exception as e:                   # joining worked; only the reboot memory failed
            print("could not save to netplan:", e, flush=True)
        status = "connected:" + ip
        print("Joined", ssid, "->", status, flush=True)
    except Exception as e:
        print("Wi-Fi error:", e, flush=True)
        status = "failed"
    finally:
        busy.release()


def networks():
    """Wi-Fi networks the Pi can see, strongest first (max 12, so it fits in one Bluetooth read)."""
    try:
        wpa("scan")
        time.sleep(3)
        best = {}
        for line in wpa("scan_results").splitlines()[1:]:
            f = line.split("\t")
            if len(f) < 5 or not f[4] or f[4].startswith("\\x00"):
                continue
            dbm = int(f[2]); lock = "WPA" in f[3] or "WEP" in f[3]
            if f[4] not in best or dbm > best[f[4]]["dbm"]:
                best[f[4]] = {"ssid": f[4], "dbm": dbm, "lock": lock}
        out = sorted(best.values(), key=lambda n: -n["dbm"])[:12]
        while out and len(json.dumps(out, separators=(",", ":")).encode()) > 500:
            out.pop()
        return out
    except Exception:
        return []


nets_cache = {"t": 0.0, "v": []}


def on_nets_read():
    if not verified():
        return list(b"[]")
    if time.time() - nets_cache["t"] > 15:
        nets_cache["v"] = networks(); nets_cache["t"] = time.time()
    return list(json.dumps(nets_cache["v"], separators=(",", ":")).encode("utf-8"))


def on_wifi_write(value, options):
    global status
    try:
        data = json.loads(bytes(value).decode("utf-8"))
        if not check_id(data.get("id", "")):
            return
        ssid = str(data["ssid"]).strip()
        if not ssid:
            raise ValueError("empty ssid")
        # join in a thread so the Bluetooth write returns right away
        threading.Thread(target=join_wifi, args=(ssid, str(data.get("password", ""))), daemon=True).start()
    except (ValueError, KeyError, TypeError):
        status = "failed"


def on_id_write(value, options):
    global status
    try:
        data = json.loads(bytes(value).decode("utf-8"))
        rid = data.get("id", "") if isinstance(data, dict) else data
    except ValueError:
        rid = bytes(value).decode("utf-8", "replace")
    if check_id(rid):
        status = "verified"
        print("robot ID verified", flush=True)


def on_status_read():
    return list(status.encode("utf-8"))


if __name__ == "__main__":
    name = "MONI"
    dongle = list(adapter.Adapter.available())[0]
    try:
        dongle.alias = name          # the name phones show (was the host name "raspberrypi")
    except Exception as e:
        print("could not set the Bluetooth name:", e, flush=True)
    ble = peripheral.Peripheral(dongle.address, local_name=name)
    ble.add_service(srv_id=1, uuid=SERVICE_UUID, primary=True)
    ble.add_characteristic(
        srv_id=1, chr_id=1, uuid=WIFI_UUID, value=[], notifying=False,
        flags=["write"], write_callback=on_wifi_write,
    )
    ble.add_characteristic(
        srv_id=1, chr_id=2, uuid=STATUS_UUID, value=[], notifying=False,
        flags=["read"], read_callback=on_status_read,
    )
    ble.add_characteristic(
        srv_id=1, chr_id=3, uuid=NETS_UUID, value=[], notifying=False,
        flags=["read"], read_callback=on_nets_read,
    )
    ble.add_characteristic(
        srv_id=1, chr_id=4, uuid=ID_UUID, value=[], notifying=False,
        flags=["write"], write_callback=on_id_write,
    )
    print("Advertising as " + name, flush=True)
    ble.publish()
