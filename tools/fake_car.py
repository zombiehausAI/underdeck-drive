#!/usr/bin/env python3
"""Sends telemetry as a game would.

    python3 tools/fake_car.py [forza|beamng] [port]
"""

import math
import socket
import struct
import sys
import time


def forza(t):
    data = bytearray(324)
    rpm = 3000 + 4600 * (t % 4) / 4
    struct.pack_into("<iIfff", data, 0, 1, int(t * 1000), 8000, 800, rpm)
    struct.pack_into("<3f", data, 20, 9 * math.sin(t), 0, 4 * math.cos(t))
    struct.pack_into("<17fHBBBBBBbbb", data, 244, 0, 0, 0, 47.5, 250000, 420,
                     150, 190, 200, 235, 11.6, 0.62, 1000, 83.25, 84.9, 31.4 + t % 60, 200,
                     2, 3, 230, 0, 0, 0, 4, 20, 0, 0)
    return bytes(data)


def beamng(t):
    return struct.pack("<I4sHBB7fII3f16s16si", int(t * 1000), b"beam", 0, 4, 0, 27.0,
                       3000 + 3500 * (t % 4) / 4, 0.4, 92, 0.55, 0, 101, 1 | 4 | 1024, 4,
                       0.7, 0.0, 0.0, b"", b"", 0)


if __name__ == "__main__":
    make = beamng if "beamng" in sys.argv else forza
    port = next((int(a) for a in sys.argv[1:] if a.isdigit()), 9999)
    out = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    print(f"Sending to 127.0.0.1:{port}")
    began = time.monotonic()
    while True:
        out.sendto(make(time.monotonic() - began), ("127.0.0.1", port))
        time.sleep(1 / 60)
