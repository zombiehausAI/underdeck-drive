"""The two kinds of telemetry, read into one shape. Speed is in m/s, temperatures in Celsius and
boost in bar. A value a game does not send is left out."""

import math
import struct

SLED = 232  # Forza's first part, shared by every version
DASH = struct.Struct("<17fHBBBBBBbbb")
# Where the second part starts, by the size of the packet.
FORZA = {232: None, 311: 232, 324: 244, 331: 232}
OUTGAUGE = struct.Struct("<I4sHBB7fII3f16s16s")
LIGHTS = {"shift": 1, "highBeam": 2, "handbrake": 4, "pitLimiter": 8, "traction": 16,
          "left": 32, "right": 64, "oil": 256, "battery": 512, "abs": 1024}


def celsius(fahrenheit):
    return (fahrenheit - 32) / 1.8


def forza(data):
    running, _, top, idle, rpm = struct.unpack_from("<iIfff", data)
    if not running:
        return {"idle": True}  # in a menu, where the numbers are all zero
    out = {"source": "Forza", "rpm": rpm, "maxRpm": top, "idleRpm": idle}
    ax, _, az = struct.unpack_from("<3f", data, 20)
    out["lateral"], out["forward"] = ax / 9.81, az / 9.81
    start = FORZA[len(data)]
    if start is None:
        vx, vy, vz = struct.unpack_from("<3f", data, 32)
        out["speed"] = math.sqrt(vx * vx + vy * vy + vz * vz)
        return out
    (_, _, _, speed, power, torque, fl, fr, rl, rr, boost, fuel, _, best, last, current, _,
     lap, position, throttle, brake, clutch, handbrake, gear, steer, _, _) = DASH.unpack_from(data, start)
    out.update(
        speed=speed, power=max(0.0, power), torque=max(0.0, torque),
        tyres=[celsius(t) for t in (fl, fr, rl, rr)], boost=boost * 0.0689476, fuel=fuel,
        bestLap=best, lastLap=last, currentLap=current, lap=lap + 1, position=position,
        throttle=throttle / 255, brake=brake / 255, clutch=clutch / 255, handbrake=handbrake > 0,
        gear="R" if gear == 0 else "N" if gear == 11 else str(gear), steer=steer / 127)
    return out


def outgauge(data):
    (_, _, flags, gear, _, speed, rpm, turbo, water, fuel, _, oil, have, lit,
     throttle, brake, clutch, _, _) = OUTGAUGE.unpack_from(data)
    return {"source": "OutGauge", "speed": speed, "rpm": rpm,
            "gear": "R" if gear == 0 else "N" if gear == 1 else str(gear - 1),
            "boost": turbo, "water": water, "oilTemp": oil, "fuel": fuel,
            "throttle": throttle, "brake": brake, "clutch": clutch,
            "handbrake": bool(lit & LIGHTS["handbrake"]),
            "lamps": {name: bool(lit & bit) for name, bit in LIGHTS.items() if have & bit}}


def read(data):
    """None for a packet that is neither, or that holds nonsense."""
    try:
        if len(data) in FORZA:
            out = forza(data)
        elif len(data) in (OUTGAUGE.size, OUTGAUGE.size + 4):
            out = outgauge(data)
        else:
            return None
    except struct.error:
        return None
    numbers = [v for value in out.values() for v in (value if isinstance(value, list) else [value])
               if isinstance(v, float)]
    return out if all(map(math.isfinite, numbers)) else None
