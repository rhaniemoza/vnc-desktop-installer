#!/bin/bash
# Buka tunnel publik ke noVNC (port 6080) + print URL-nya.
# Urutan: Cloudflare Quick Tunnel dulu, kalau gagal (biasanya 429 rate-limit
# dari IP yang dipakai bareng-bareng) fallback ke Pinggy (gratis, tanpa akun).
# Bagian 3 dari install.sh — bisa dijalankan sendiri kalau tunnel mati.
set -u

TUNNEL_URL=""
nohup cloudflared tunnel --url http://localhost:6080 > /tmp/vnc-tunnel.log 2>&1 &
sleep 12
TUNNEL_URL=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /tmp/vnc-tunnel.log | head -1 || true)

if [ -z "$TUNNEL_URL" ]; then
  echo "Cloudflare Quick Tunnel gagal, fallback ke Pinggy..."
  pkill -x cloudflared || true
  sleep 1
  nohup ssh -o StrictHostKeyChecking=no -p 443 -R0:localhost:6080 a.pinggy.io > /tmp/vnc-tunnel.log 2>&1 &
  sleep 15
  TUNNEL_URL=$(grep -o 'https://[a-zA-Z0-9.-]*\.pinggy[^ ]*' /tmp/vnc-tunnel.log | grep -v dashboard | head -1 || true)
fi

if [ -n "$TUNNEL_URL" ]; then
  echo "Link desktop: $TUNNEL_URL/vnc.html"
  echo "Password VNC: $(cat /root/vnc_password.txt 2>/dev/null || echo '(lihat /root/vnc_password.txt)')"
  echo "Catatan: tunnel gratis kedaluwarsa ~60 menit. Kalau link mati, jalankan lagi script ini."
else
  echo "Tunnel gagal dibuat. Cek /tmp/vnc-tunnel.log, lalu coba lagi."
  exit 1
fi
