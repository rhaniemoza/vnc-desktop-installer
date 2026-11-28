#!/bin/bash
# Hapus desktop VNC: stop proses + hapus password + profil Chrome.
# Paket (xvfb, x11vnc, novnc, openbox, Chrome, cloudflared) TIDAK dihapus
# otomatis — hapus manual kalau memang mau bersih total (perintahnya dicetak di akhir).
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$SCRIPT_DIR/stop.sh" || true
rm -f /root/vnc_password.txt
rm -rf /root/.vnc /root/chrome-profile
rm -f /tmp/xvfb.log /tmp/openbox.log /tmp/x11vnc.log /tmp/chrome.log /tmp/websockify.log /tmp/vnc-tunnel.log
echo "Desktop VNC terhapus (proses + password + profil)."
echo "Untuk hapus paketnya juga:"
echo "  sudo apt-get remove -y xvfb x11vnc novnc openbox google-chrome-stable cloudflared"
