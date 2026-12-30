#!/bin/bash
# Run AvNav in the foreground with the plugin from the mounted sources.
# A running AvNav is stopped first, so this also restarts it.

# always run as vscode, so that no root-owned files end up in the data directory
if [ "$(id -u)" = 0 ]; then
    exec setpriv --reuid=vscode --regid=vscode --init-groups env HOME=/home/vscode "$0" "$@"
fi

if [ -z "$PLUGIN_DIR" ]; then
    # sudo drops the environment
    PLUGIN_DIR=$(ls -d /workspaces/*/weather-route-viewer | head -1)
fi

mkdir -p /var/lib/avnav/plugins
ln -sfn "$PLUGIN_DIR" /var/lib/avnav/plugins/weather-route-viewer

# AvNav takes several seconds to exit and holds its port until then
pkill -f "avnav_serve[r].py"
for _ in $(seq 30); do
    pgrep -f "avnav_serve[r].py" > /dev/null || break
    sleep 0.5
done
pkill -9 -f "avnav_serve[r].py" && sleep 0.5

exec /usr/bin/avnav -q -b /var/lib/avnav
