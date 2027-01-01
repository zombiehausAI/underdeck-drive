# Driving dashboard for Underdeck

A plugin for [Underdeck](https://github.com/zombiehausAI/underdeck) that turns a touchscreen into
an instrument cluster for racing and driving games.

> [!NOTE]
> Early software. It has been tried only against the pretend car in `tools/`, not yet against a
> real game.

## Games
| Game | What it sends | Where to turn it on |
|---|---|---|
| Forza Horizon and Forza Motorsport | Data Out | Settings, HUD and Gameplay: Data Out on, IP `127.0.0.1`, port `9999` |
| BeamNG.drive | OutGauge | Options, Other, Protocols: OutGauge on, IP `127.0.0.1`, port `9999` |

Other games that send OutGauge should work too. Truck simulators are not supported: they need a
separate telemetry plugin.

## What it shows
- **Cluster:** shift lights, revs, gear, speed, throttle, brake, fuel, boost, and power or water
  temperature.
- **Race:** lap times, position, tyre temperatures and g-force. BeamNG sends none of these.

BeamNG names no redline, so the highest revs seen stand in for it.

Speed and temperatures switch between metric and imperial with a tap. The screen takes over when a
game starts sending and comes back after a minute of silence.

## Install
In Underdeck, open **Customise > Plugins**, choose **Add from GitHub** and type
`zombiehausAI/underdeck-drive`.

From a copy of this repository instead: run `./install.sh`, restart Underdeck, and turn **Driving
dashboard** on under Customise, Plugins.

## A console or another computer
By default only this computer is heard. For a game on a console or another PC, set **Listen on** to
`0.0.0.0` in the plugin's settings and point the game at this computer's address. Anything on your
network can then send it readings, and your firewall may need the UDP port opened.

## Without a game
    python3 tools/fake_car.py            # as Forza
    python3 tools/fake_car.py beamng     # as BeamNG
    python3 tests/test_plugin.py         # expects the Underdeck checkout in ../underdeck

## Licence
MIT.
