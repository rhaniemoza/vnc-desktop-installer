# VNC Desktop Installer

Satu perintah, desktop Linux + Chrome + noVNC langsung jadi di VPS. Buka linknya dari HP atau laptop, masukin password, langsung dapat desktop lengkap dengan browser.

> Terbukti jalan 28 Nov 2026 di VM Ubuntu (Colab): Xvfb + openbox + x11vnc + Chrome + noVNC, diakses lewat tunnel Pinggy.

## Sekali install

```bash
curl -fsSL https://raw.githubusercontent.com/rhaniemoza/vnc-desktop-installer/main/install.sh | sudo bash
```

Selesai. Script akan mencetak **link desktop** dan **password VNC**. Simpan keduanya.

> Disarankan baca dulu isi `install.sh` sebelum di-pipe ke bash. Script ini cuma download paket dari apt + .deb resmi Google dan Cloudflare, tidak ada yang lain.

## Yang diinstall

| Komponen | Fungsi |
| --- | --- |
| Xvfb | Layar virtual 1280x800 |
| openbox | Window manager ringan |
| x11vnc | Server VNC (port 5900) |
| noVNC (websockify) | Desktop di browser (port 6080) |
| Google Chrome | Browser di dalam desktop (port debug 9222) |
| cloudflared / Pinggy | Tunnel publik biar bisa dibuka dari mana saja |

## Cara buka desktopnya

1. Buka link yang dicetak installer (`.../vnc.html`).
2. Kalau muncul halaman peringatan Pinggy, klik **Enter site**.
3. Klik **Connect**, masukin **password VNC** yang dicetak installer (juga tersimpan di `/root/vnc_password.txt` di VPS).
4. Di dalam desktop sudah ada Chrome yang terbuka.

## Perintah lain

```bash
# Jalankan desktop saja (kalau sudah pernah setup)
sudo bash scripts/start.sh

# Buat tunnel baru (kalau link lama mati)
sudo bash scripts/tunnel.sh

# Berhentikan desktop + tunnel
sudo bash scripts/stop.sh

# Hapus total (proses + password + profil Chrome)
sudo bash scripts/uninstall.sh
```

## Syarat

- VPS / VM **Ubuntu atau Debian x86_64** (diuji di Ubuntu 22.04).
- Akses **root / sudo**.
- Ruang disk kosong **~1 GB** (Chrome + paket desktop).
- Port lokal **5900, 6080, 9222** tidak dipakai aplikasi lain.

## Batasan (jujur)

- **Tunnel gratis kedaluwarsa ~60 menit.** Cloudflare Quick Tunnel kadang 429 (rate-limit dari IP yang dipakai bareng-bareng) — installer otomatis fallback ke Pinggy. Kalau link mati, jalankan `scripts/tunnel.sh` lagi untuk link baru.
- **Bukan RDP beneran** — ini VNC lewat browser (noVNC). Fungsinya sama: desktop jarak jauh.
- **VPS harus nyala.** Kalau VPS auto-pause / mati, desktop ikut mati. Jalankan lagi `scripts/start.sh` + `scripts/tunnel.sh` setelah VPS nyala.
- **Jangan login akun penting di desktop ini** kalau linknya dibagikan ke orang lain — siapa pun yang punya link + password bisa mengontrol desktopnya.
- Password VNC dibuat random tiap install. Ganti password: jalankan `setup.sh` lagi, atau `x11vnc -storepasswd <password-baru> /root/.vnc/passwd` lalu restart `start.sh`.

## Troubleshooting

| Gejala | Penyebab / solusi |
| --- | --- |
| `noVNC tidak merespons` saat install | Xvfb/x11vnc gagal start. Cek `/tmp/x11vnc.log` dan `/tmp/websockify.log`. Pastikan port 5900/6080 bebas. |
| Link tunnel tidak muncul | Cloudflare 429 + Pinggy gagal. Tunggu sebentar, jalankan `scripts/tunnel.sh` lagi. |
| Halaman Pinggy "Caution" | Normal untuk tunnel gratis. Klik **Enter site**. |
| `apt install chromium-browser` | Jangan dipakai — paket itu cuma stub snap. Installer ini pakai .deb resmi Google. |
| Desktop hitam setelah Connect | Tunggu beberapa detik, atau refresh halaman. Cek `ps aux \| grep Xvfb` di VPS. |

## Lisensi

MIT — bebas dipakai, diubah, dan dibagikan.
