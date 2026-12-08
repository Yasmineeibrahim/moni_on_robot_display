# Moni on Robot Display - Project Overview

Flutter app (iPad first, Android also works) that sets up and controls the Moni robot (Raspberry Pi).

## App flow

1. **Start screen** - animated intro, "Ready When You Are".
2. **Robot ID** (`ConnectScreen`) - 5-digit ID, prefilled with the last verified ID.
   The app first looks for the robot on the Wi-Fi (`RobotFinder`): saved address, then
   `raspberrypi.local:8080`, then a sweep of the whole subnet on port 8080. A robot matches when
   `GET /id?id=<id>` returns `{"name":"MONI","ok":true}`. Found -> straight to the success screen.
   Only robots with another ID -> "Wrong robot ID". Nothing found -> Bluetooth setup (step 3).
   The link "Set up the robot's Wi-Fi" goes to the Bluetooth setup directly.
3. **Wi-Fi setup over Bluetooth** (`WifiScreen`) - one screen driven by `WifiSetupCubit`:
   searching -> network list -> password -> joining -> success or failure.
4. **Successful connection** - shown only after the robot answers `GET /state` over Wi-Fi.
5. **Scan options** - specific area or whole area (3D floor plan).
6. **Scan** - press and hold the record button to start. No connection feedback is shown here;
   connection problems are reported during step 3.
7. **Settings** - shows the robot IP and port (from the saved address).

## Bluetooth Wi-Fi setup protocol

The robot advertises as `MONI` (no ID in the name) when it has had no Wi-Fi for about a minute.
There is no pairing - connect from the app, never from iPad Settings.

| Characteristic | UUID | Use |
|---|---|---|
| Service | `6d6f6e69-0001-4000-8000-526f626f7400` | |
| Wi-Fi (write) | `...0002...` | `{"id","ssid","password"}` |
| Status (read) | `...0003...` | `idle`, `connecting`, `verified`, `connected:<ip>`, `failed`, `wrong_id`, `locked` |
| Networks (read) | `...0004...` | `[{"ssid","dbm","lock"}]`, only after the ID is verified |
| ID (write) | `...0005...` | `{"id"}`, answer is `verified`, `wrong_id` or `locked` |

Steps in the app (`lib/services/robot_wifi_setup_service.dart`):

1. Scan for the service UUID or the name `MONI`; collect every robot, strongest signal first.
2. Connect, discover services, write the typed ID, read the status (up to about 3 s).
   `wrong_id` -> try the next robot; none left -> "Wrong robot ID". `locked` -> wait 1 minute.
3. Read the networks, let the user pick one and enter the password.
4. Write the join JSON, then poll the status every second for up to 60 s.
   `connected:<ip>` saves `http://<ip>:8080`. `failed` lets the user retry.
   If Bluetooth drops while connecting, wait up to 30 s and try the saved address.
5. If a join returns `wrong_id` (verification lasts 10 minutes), verify again once and resend.

The robot code is in `pi/ble_wifi_setup.py`.

## Robot HTTP API (port 8080)

- `GET /state` - used to check the robot is reachable (2 s timeout, 4 tries).
- `GET /nav?c=<json>` - scan commands: `explore` (whole area), `explore_area` with `poly`
  (specific area), `pause`, `resume`, `area_finish`.
- `GET /stop?all=1` - the red STOP button.
- `GET /map.png` - map picture for drawing the area (size and position from `/state` -> `map`).
- A scan only counts as started once `/state` shows `nav.mode` = `exploring` or `area`
  (checked every 500 ms for up to 3 s); otherwise `nav.msg` and `health` reason are shown.

## Code structure

```
lib/
  core/animation/        AnimatedCubit, LoopCubit (cubits that own animation controllers)
  custom widgets/        reusable widgets; those with logic have widget/ and cubit/ folders
  models/                WifiNetwork, RobotWifiStatus, small data classes
  painters/              all CustomPainter classes, one per file
  services/              RobotWifiSetupService, RobotAddressStore, RobotBleException
  onboarding and connection/   cubits and screens for start, ID, Wi-Fi, success, failure
  scanning/              scan options and scan screens, ScanBloc, RobotService
  settings/              settings screen and cubit
```

Rules used in the project:

- All widgets are `StatelessWidget`; state lives in cubits/blocs (bloc/flutter_bloc).
- Animated widgets get their ticker from `AnimatedCubit`.
- One class per file.

## Saved data (shared_preferences)

- `robot_base_url` - last working robot address, e.g. `http://192.168.137.20:8080`.
- `robot_id` - last verified robot ID.

## Platform setup

- iOS `Info.plist`: `NSBluetoothAlwaysUsageDescription`, `NSBluetoothPeripheralUsageDescription`.
- Android: `BLUETOOTH_SCAN` (neverForLocation), `BLUETOOTH_CONNECT`; `BLUETOOTH`, `BLUETOOTH_ADMIN`
  and `ACCESS_FINE_LOCATION` for Android 11 and older.

## Testing the Wi-Fi setup on the iPad

1. Turn off the laptop hotspot and wait about 1 minute for the robot to start advertising.
2. Open the app, tap the start button; the Robot ID is prefilled or type it.
3. Pick the network (e.g. `PiLaptop`), type its password.
4. Turn the hotspot back on and tap Connect.
5. Expect "Robot is joining...", then "Connecting to the robot...", then the success screen.
6. Open Settings (top bar) to see the robot IP and port.

## Known gaps

- The `/state` field names for the map (`map.w`, `map.h`, `map.res`, `map.ox`, `map.oy`, `map.seq`)
  and the scan values are assumed; `MOBILE_APP_BRIEF.md` is not in this repo to check them.
- Not yet implemented from the robot brief: drive screen, map screen, area polygon scan,
  scans list, status bar, offline banner.
- Nothing here has been tested against the real robot from the app yet.
