"""UNDERDECK names the Underdeck checkout, ../underdeck by default."""

import json
import os
import queue
import socket
import struct
import subprocess
import sys
import threading
import time
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PLUGIN = ROOT / "drive"
UNDERDECK = Path(os.environ.get("UNDERDECK", ROOT.parent / "underdeck"))
sys.dont_write_bytecode = True
sys.path[:0] = [str(PLUGIN), str(ROOT / "tools")]

import fake_car  # noqa: E402
import listener  # noqa: E402
import packets  # noqa: E402


class Recorder:
    def __init__(self):
        self.said = []

    def game(self, running):
        self.said.append(("game", running))

    def send(self, **values):
        self.said.append(("car", values["car"]))


class Reading(unittest.TestCase):
    def test_forza(self):
        car = packets.read(fake_car.forza(0))
        self.assertEqual((car["gear"], car["lap"], car["position"]), ("4", 3, 3))
        self.assertAlmostEqual(car["speed"], 47.5)
        self.assertAlmostEqual(car["tyres"][0], 65.55, places=1)

    def test_outgauge(self):
        car = packets.read(fake_car.beamng(0))
        self.assertEqual((car["gear"], car["handbrake"]), ("3", True))
        self.assertAlmostEqual(car["water"], 92)
        self.assertNotIn("tyres", car)

    def test_rubbish_is_ignored(self):
        self.assertIsNone(packets.read(b"hello"))
        broken = bytearray(fake_car.forza(0))
        struct.pack_into("<f", broken, 16, float("nan"))
        self.assertIsNone(packets.read(bytes(broken)))

    def test_a_menu_does_not_take_the_screen(self):
        said = Recorder()
        listener.Listener(said).take(packets.read(bytes(324)), 1.0)
        self.assertEqual(said.said, [])

    def test_the_screen_comes_back_after_silence(self):
        said = Recorder()
        heard = listener.Listener(said)
        heard.take(packets.read(fake_car.beamng(0)), 100.0)
        heard.take(None, 130.0)
        heard.take(None, 161.0)
        self.assertEqual([s for s in said.said if s[0] == "game"], [("game", True), ("game", False)])
        self.assertEqual(said.said[1][1]["maxRpm"], 6000)


class Backend(unittest.TestCase):
    """The backend as Underdeck runs it, fed over the network."""

    def test_shows_what_arrives(self):
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as spare:
            spare.bind(("127.0.0.1", 0))
            port = spare.getsockname()[1]
        environment = dict(os.environ, PYTHONPATH=str(UNDERDECK / "python"), PYTHONDONTWRITEBYTECODE="1")
        backend = subprocess.Popen([sys.executable, "backend.py"], cwd=PLUGIN, env=environment,
                                   stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
        messages = queue.Queue()
        threading.Thread(target=lambda: [messages.put(json.loads(line)) for line in backend.stdout],
                         daemon=True).start()
        try:
            backend.stdin.write(json.dumps({"settings": {"port": str(port)}}) + "\n")
            backend.stdin.flush()
            out = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            end, car = time.monotonic() + 10, None
            while car is None and time.monotonic() < end:
                out.sendto(fake_car.forza(0), ("127.0.0.1", port))
                try:
                    car = messages.get(timeout=0.1).get("values", {}).get("car")
                except queue.Empty:
                    pass
            out.close()
            self.assertEqual(car["source"], "Forza")
        finally:
            backend.stdin.close()
            backend.wait(5)
            backend.stdout.close()


if __name__ == "__main__":
    unittest.main()
