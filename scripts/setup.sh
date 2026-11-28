#!/bin/bash
# Setup desktop VNC (noVNC) + Chrome di VPS/VM Ubuntu/Debian x86_64.
# Bagian 1 dari install.sh (dipisah supaya bisa dijalankan sendiri).
# Terbukti jalan di VM Ubuntu Colab 28 Nov 2026.
set -euo pipefail
if [ "$(id -u)" -ne 0 ]; then echo "Jalankan dengan sudo."; exit 1; fi
export DEBIAN_FRONTEND=noninteractive

# 1. Paket desktop
apt-get update -y
apt-get install -y xvfb x11vnc novnc openbox curl wget openssl openssh-client iproute2 x11-utils python3

# 2. Google Chrome (.deb resmi Google — apt install chromium-browser hanya stub snap, jangan pakai)
curl -fsSL -o /tmp/google-chrome-stable_current_amd64.deb \
  https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
apt-get install -y /tmp/google-chrome-stable_current_amd64.deb
google-chrome --version

# 3. cloudflared (Quick Tunnel, tanpa akun)
curl -fsSL -o /tmp/cloudflared.deb \
  https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
apt-get install -y /tmp/cloudflared.deb
cloudflared --version

# 4. Password VNC random (gerbang akses, bukan kredensial Google)
VNC_PASS=$(openssl rand -hex 4)
echo "$VNC_PASS" > /root/vnc_password.txt
chmod 600 /root/vnc_password.txt
mkdir -p /root/.vnc
x11vnc -storepasswd "$VNC_PASS" /root/.vnc/passwd
echo "SETUP DONE — password VNC tersimpan di /root/vnc_password.txt"
which Xvfb x11vnc websockify google-chrome cloudflared openbox
ls /usr/share/novnc/vnc.html
