#!/usr/bin/env python3
"""HTTP side of the robot, used by the app once the Wi-Fi is set up.

The BLE script (ble_wifi_setup.py) only gives the Pi its Wi-Fi. This server
is what the scan screen talks to:

  GET  /status      -> 200 "ready"   (the app's "Robot not found" check)
  POST /scan/start  -> 200 "started" (put the code that starts exploring in
                                      start_scan() below)

Run it on the Pi (it must keep running, e.g. as a systemd service):

  python3 robot_server.py
"""
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = 8000  # must match RobotService.port in the app


def start_scan():
    # TODO: start the robot's exploration here.
    print("Scan started")


class Handler(BaseHTTPRequestHandler):
    def _reply(self, code, text):
        body = text.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/status":
            self._reply(200, "ready")
        else:
            self._reply(404, "not found")

    def do_POST(self):
        if self.path == "/scan/start":
            start_scan()
            self._reply(200, "started")
        else:
            self._reply(404, "not found")


if __name__ == "__main__":
    # 0.0.0.0 so the iPad can reach it over the Wi-Fi
    print("Robot server listening on port", PORT)
    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
