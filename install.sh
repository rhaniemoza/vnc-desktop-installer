#!/bin/bash
# VNC Desktop Installer — satu perintah, desktop + Chrome + noVNC + tunnel langsung jadi.
# Untuk VPS / VM Ubuntu/Debian x86_64. Dijalankan sebagai root (sudo).
# Terbukti jalan di VM Ubuntu Colab (28 Nov 2026): Xvfb + openbox + x11vnc + Chrome + noVNC.
set -euo pipefail

# 0. Harus root
if [ "$(id -u)" -ne 0 ]; then
  echo "Jalankan dengan sudo:"
  echo "  curl -fsSL https://raw.githubusercontent.com/rhaniemoza/vnc-desktop-installer/main/install.sh | sudo bash"
  exit 1
fi
export DEBIAN_FRONTEND=noninteractive

# 1. Paket desktop
echo "== [1/6] Install paket desktop =="
apt-get update -y
apt-get install -y xvfb x11vnc novnc openbox curl wget openssl openssh-client iproute2 x11-utils python3

# 2. Google Chrome (.deb resmi Google)
echo "== [2/6] Install Google Chrome =="
curl -fsSL -o /tmp/google-chrome-stable_current_amd64.deb \
  https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
apt-get install -y /tmp/google-chrome-stable_current_amd64.deb
google-chrome --version

# 3. cloudflared (Quick Tunnel, tanpa akun)
echo "== [3/6] Install cloudflared =="
curl -fsSL -o /tmp/cloudflared.deb \
  https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
apt-get install -y /tmp/cloudflared.deb
cloudflared --version

# 4. Password VNC random (gerbang akses, bukan kredensial Google)
echo "== [4/6] Set password VNC =="
VNC_PASS=$(openssl rand -hex 4)
echo "$VNC_PASS" > /root/vnc_password.txt
chmod 600 /root/vnc_password.txt
mkdir -p /root/.vnc
x11vnc -storepasswd "$VNC_PASS" /root/.vnc/passwd

# 5. Jalankan desktop: Xvfb + openbox + x11vnc + Chrome + noVNC
echo "== [5/6] Jalankan desktop =="
nohup Xvfb :99 -screen 0 1280x800x24 > /tmp/xvfb.log 2>&1 &
sleep 3
DISPLAY=:99 nohup openbox > /tmp/openbox.log 2>&1 &
sleep 2
nohup x11vnc -display :99 -forever -shared -rfbauth /root/.vnc/passwd \
  -rfbport 5900 -noxdamage > /tmp/x11vnc.log 2>&1 &
sleep 3
nohup env DISPLAY=:99 google-chrome --no-sandbox --disable-gpu \
  --disable-dev-shm-usage --no-first-run --window-size=1280,800 \
  --remote-debugging-port=9222 --user-data-dir=/root/chrome-profile \
  https://www.google.com > /tmp/chrome.log 2>&1 &
sleep 6
nohup websockify --web=/usr/share/novnc 6080 localhost:5900 \
  > /tmp/websockify.log 2>&1 &
sleep 3

# Cek noVNC hidup
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:6080/vnc.html || true)
if [ "$HTTP_CODE" != "200" ]; then
  echo "ERROR: noVNC tidak merespons (HTTP $HTTP_CODE). Cek log: /tmp/websockify.log /tmp/x11vnc.log"
  exit 1
fi

# 6. Tunnel publik: Cloudflare dulu, fallback Pinggy (gratis, tanpa akun)
echo "== [6/6] Buka tunnel publik =="
TUNNEL_URL=""
nohup cloudflared tunnel --url http://localhost:6080 > /tmp/vnc-tunnel.log 2>&1 &
sleep 12
TUNNEL_URL=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /tmp/vnc-tunnel.log | head -1 || true)
if [ -z "$TUNNEL_URL" ]; then
  echo "Cloudflare Quick Tunnel gagal (biasanya rate-limit 429), fallback ke Pinggy..."
  pkill -x cloudflared || true
  sleep 1
  nohup ssh -o StrictHostKeyChecking=no -p 443 -R0:localhost:6080 a.pinggy.io > /tmp/vnc-tunnel.log 2>&1 &
  sleep 15
  TUNNEL_URL=$(grep -o 'https://[a-zA-Z0-9.-]*\.pinggy[^ ]*' /tmp/vnc-tunnel.log | grep -v dashboard | head -1 || true)
fi

echo
echo "================ SELESAI ================"
if [ -n "$TUNNEL_URL" ]; then
  echo "Link desktop: $TUNNEL_URL/vnc.html"
else
  echo "Tunnel gagal dibuat. Desktop tetap jalan lokal di http://localhost:6080/vnc.html"
  echo "Coba lagi: bash scripts/tunnel.sh"
fi
echo "Password VNC: $VNC_PASS  (tersimpan di /root/vnc_password.txt)"
echo "Cara buka: klik link -> kalau ada halaman peringatan Pinggy, klik 'Enter site'"
echo "  -> klik Connect -> masukin password di atas."
echo "Tunnel gratis kedaluwarsa ~60 menit. Berhenti: bash scripts/stop.sh"
echo "========================================="
