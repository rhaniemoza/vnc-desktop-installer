#!/bin/bash
# Berhentikan desktop VNC + tunnel (Xvfb, openbox, x11vnc, Chrome, noVNC, tunnel).
# Pola pkill ditulis dengan [x] supaya tidak membunuh shell-nya sendiri.
pkill -f 'Xvfb :9[9]' || true
pkill -x openbox || true
pkill -x x11vnc || true
pkill -x websockify || true
pkill -x cloudflared || true
pkill -f 'a.pinggy[.]io' || true
pkill -f 'google-chrom[e]' || true
sleep 1
pgrep -af 'Xvfb|x11vnc|websockify|cloudflared' | grep -v grep || echo "Desktop VNC berhenti."
