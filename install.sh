#!/bin/sh
mkdir -p /root/Games /usr/local/bin /usr/share/applications
cp sm64_native /root/Games/sm64_native
cp sm64 /usr/local/bin/sm64
cp sm64-run /usr/local/bin/sm64-run
cp sm64.desktop /usr/share/applications/sm64.desktop
chmod +x /root/Games/sm64_native /usr/local/bin/sm64 /usr/local/bin/sm64-run
rc-service n72-ui restart 2>/dev/null || true
echo "Super Mario 64 installed to n72-ui!"
