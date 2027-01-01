"""The driving dashboard for Underdeck. It listens for the telemetry a racing game sends, shows
it, and sends nothing back."""

import underdeck

from listener import Listener

plugin = underdeck.Plugin()
listener = Listener(plugin)

plugin.on_settings(listener.configure)
listener.start()
plugin.run()
