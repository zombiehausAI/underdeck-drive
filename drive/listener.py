"""Receives telemetry and passes it on, no faster than a screen can use it."""

import socket
import threading
import time

import packets

PORT = 9999
PACE = 1 / 30  # seconds between readings shown
SILENCE = 60  # seconds without a packet before the screen is given back, menus and pauses included


class Listener:
    def __init__(self, plugin):
        self.plugin = plugin
        self.wanted = ("127.0.0.1", PORT)
        self.socket = self.bound = None
        self.playing = False
        self.heard = self.shown = 0.0
        self.top = 6000.0  # OutGauge names no redline, so the highest revs seen stand in

    def configure(self, settings):
        try:
            port = int(str(settings.get("port", "")).strip() or PORT)
        except ValueError:
            port = PORT
        port = port if 0 < port < 65536 else PORT
        self.wanted = (str(settings.get("address", "")).strip() or "127.0.0.1", port)

    def start(self):
        threading.Thread(target=self._run, daemon=True).start()

    def _open(self):
        wanted = self.wanted
        if self.socket:
            self.socket.close()
            self.socket = None
        self.bound = wanted
        try:
            self.socket = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            self.socket.bind(wanted)
            self.socket.settimeout(0.5)
            self.plugin.send(link={"ok": True, "port": wanted[1], "text": ""})
        except (OSError, UnicodeError) as error:
            self.socket = None
            self.plugin.send(link={"ok": False, "port": wanted[1],
                                   "text": f"Cannot listen on {wanted[0]} port {wanted[1]}: {error}"})

    def _run(self):
        while True:
            if self.bound != self.wanted:
                self._open()
            if not self.socket:
                time.sleep(0.5)
                continue
            try:
                data = self.socket.recv(2048)
            except TimeoutError:
                data = None
            self.take(packets.read(data) if data else None, time.monotonic())

    def take(self, reading, now):
        if reading:
            self.heard = now
            if not reading.get("idle") and not self.playing:
                self.playing = True
                self.plugin.game(True)
            if not reading.get("idle") and now - self.shown >= PACE:
                self.shown = now
                if "maxRpm" not in reading:
                    self.top = max(self.top, reading.get("rpm", 0))
                    reading["maxRpm"] = self.top
                self.plugin.send(car=reading)
        if self.playing and now - self.heard > SILENCE:
            self.playing, self.top = False, 6000.0
            self.plugin.game(False)
