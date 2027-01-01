#!/usr/bin/env bash
# Puts the plugin where Underdeck looks for it, for your user. Run it again to update.
set -euo pipefail
cd "$(dirname "$0")"
target="${XDG_DATA_HOME:-$HOME/.local/share}/underdeck/plugins/drive"
if [[ ${1-} == uninstall ]]; then
    rm -rf "$target"
    echo "Removed $target"
    exit 0
fi
mkdir -p "$target"
cp drive/*.{py,qml,json} drive/LICENSE "$target/"
find "$target" -name __pycache__ -prune -exec rm -rf {} +
echo "Installed in $target"
echo "Restart Underdeck, then turn Driving dashboard on under Customise, Plugins."
