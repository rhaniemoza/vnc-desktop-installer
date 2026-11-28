#!/bin/bash
# Jalankan desktop VNC: Xvfb + openbox + x11vnc + Chrome + websockify (noVNC).
# Semua di bawah nohup + log, supaya tahan terhadap putusnya koneksi ssh.
# Bagian 2 dari install.sh. Password VNC dari /root/.vnc/passwd (dibuat saat setup).
set -x

# 1. X virtual framebuffer 1280x800
nohup Xvfb :99 -screen 0 1280x800x24 > /tmp/xvfb.log 2>&1 &
sleep 3
DISPLAY=:99 xdpyinfo 2>/dev/null | head -2 || echo "xdpyinfo tidak ada, lanjut"

# 2. Window manager ringan
DISPLAY=:99 nohup openbox > /tmp/openbox.log 2>&1 &
sleep 2

# 3. VNC server (password dari /root/.vnc/passwd)
nohup x11vnc -display :99 -forever -shared -rfbauth /root/.vnc/passwd \
  -rfbport 5900 -noxdamage > /tmp/x11vnc.log 2>&1 &
sleep 3

# 4. Chrome di desktop virtual (remote debugging juga nyala sbg cadangan)
nohup env DISPLAY=:99 google-chrome --no-sandbox --disable-gpu \
  --disable-dev-shm-usage --no-first-run --window-size=1280,800 \
  --remote-debugging-port=9222 --user-data-dir=/root/chrome-profile \
  https://www.google.com > /tmp/chrome.log 2>&1 &
sleep 6

# 5. noVNC (websockify) di port 6080 -> VNC 5900
nohup websockify --web=/usr/share/novnc 6080 localhost:5900 \
  > /tmp/websockify.log 2>&1 &
sleep 3

echo "=== STATUS ==="
ps aux | grep -E "Xvfb|openbox|x11vnc|chrome|websockify" | grep -v grep | awk '{print $2, $11, $12, $13}' | head -12
echo "=== PORTS ==="
ss -tln 2>/dev/null | grep -E "5900|6080|9222" || netstat -tln 2>/dev/null | grep -E "5900|6080|9222"
echo "=== HTTP 6080 ==="
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:6080/vnc.html
echo "=== VNC handshake ==="
python3 -c "import socket; s=socket.create_connection(('127.0.0.1',5900),timeout=5); print(s.recv(12))"
echo "=== Chrome DevTools ==="
curl -s http://localhost:9222/json/version | head -c 120; echo
echo "START DONE"
