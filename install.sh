#!/usr/bin/env bash
# Pasang dashboard KIT ASLI Royan Labs di mesin lokal (PC Linux / VPS).
# Bukan versi karangan: dashboard-nya persis dari kit kantor v0.29.0 (repo backup beku),
# datanya persis konfigurasi kantor Royan Labs (repo Kantor-KIT).
# Tidak butuh Tailscale, tidak butuh login Claude, tidak mengubah sistem (tanpa sudo).
set -euo pipefail

DIR="${ROYAN_KIT_DIR:-$HOME/royan-labs-kit-asli}"
REPO_KANTOR="Ariefroyan/Kantor-KIT"
REPO_BACKUP="Ariefroyan/Kantor-KIT-Backup"
MODE="${1:-pasang}"

gagal() { echo "❌ $*" >&2; exit 1; }

for alat in node git gh curl tar sha256sum; do
  command -v "$alat" >/dev/null 2>&1 || gagal "$alat belum terpasang. Pasang dulu (mis. sudo apt install $alat), lalu jalankan lagi skrip ini."
done
echo "Node: $(node --version) · Git: $(git --version | awk '{print $3}') · gh: $(gh --version | head -1 | awk '{print $3}')"
gh auth status >/dev/null 2>&1 || gagal "GitHub CLI belum login. Jalankan: gh auth login   (pilih GitHub.com, HTTPS, login lewat browser), lalu jalankan lagi skrip ini."


# Gerbang lisensi Royan Labs: kode lisensi dipegang owner, yang tersimpan di
# skrip ini hanya sidik jari SHA256-nya.
SIDIK_LISENSI="01d7777b3cdfc937d7a6263a8b72526b18a9dd0288ba181c693b0985654722b9"
if [ -t 0 ]; then
  printf 'Masukkan kode lisensi Royan Labs: '
  read -r KODE_LISENSI
else
  KODE_LISENSI="${ROYAN_LICENSE:-}"
  [ -n "$KODE_LISENSI" ] || { printf 'Masukkan kode lisensi Royan Labs: ' > /dev/tty; read -r KODE_LISENSI < /dev/tty; }
fi
KODE_LISENSI="$(printf '%s' "$KODE_LISENSI" | tr '[:lower:]' '[:upper:]' | tr -d '[:space:]')"
[ "$(printf '%s' "$KODE_LISENSI" | sha256sum | awk '{print $1}')" = "$SIDIK_LISENSI" ] || gagal "Kode lisensi salah. Pemasangan berhenti."
echo "✅ Lisensi Royan Labs diterima."

mkdir -p "$DIR/unduhan"
cd "$DIR"

# 1) Konfigurasi kantor Royan Labs (teks: brand, task, peran, tampilan cozy, dll.)
if [ -d repo-kantor/.git ]; then
  echo "↻ Memperbarui repo kantor…"
  git -C repo-kantor pull --ff-only
else
  echo "⬇ Mengunduh konfigurasi kantor dari $REPO_KANTOR (private)…"
  gh repo clone "$REPO_KANTOR" repo-kantor
fi

# 2) Kit asli lengkap (termasuk aset gambar dashboard) dari backup beku
if [ ! -f kit-kantor-ai/dashboard/server.mjs ]; then
  echo "⬇ Mengunduh kit asli v0.29.0 dari $REPO_BACKUP (private)…"
  gh release download v0.29.0 -R "$REPO_BACKUP" -D unduhan --clobber \
    -p 'kit-kantor-ai-v0.29.0-asli.tar.gz.part*' -p 'SHA256.txt'
  ( cd unduhan
    cat kit-kantor-ai-v0.29.0-asli.tar.gz.part* > kit-kantor-ai-v0.29.0-asli.tar.gz
    sha256sum -c SHA256.txt )
  tar -xzf unduhan/kit-kantor-ai-v0.29.0-asli.tar.gz -C "$DIR"
fi
[ -f kit-kantor-ai/dashboard/server.mjs ] || gagal "Kit asli tidak lengkap: dashboard/server.mjs tidak ditemukan."

# 3) Rakit folder kantor: dashboard kit asli + konfigurasi Royan Labs di atasnya
if [ -f kantor/.rahasia/dashboard.json ] && [ "$MODE" != "--sinkron" ]; then
  echo "ℹ Kantor sudah terpasang di $DIR/kantor — konfigurasi tidak ditimpa."
  echo "  Untuk menyinkronkan data terbaru dari GitHub: bash pasang-kit-asli.sh --sinkron"
else
  mkdir -p kantor
  cp -a kit-kantor-ai/dashboard kantor/
  cp -a repo-kantor/kantor/. kantor/
  echo "✅ Kantor terakit: dashboard kit asli + data Royan Labs (tampilan cozy)."
fi

# 4) Password dashboard bawaan kit (satu kolom password, tanpa username)
if [ ! -f kantor/.rahasia/dashboard.json ]; then
  echo "🔑 Membuat password dashboard…"
  KANTOR="$DIR/kantor" node kantor/alat/password-dashboard.mjs
  echo "   Simpan password di atas baik-baik — hanya ditampilkan sekali."
fi

# 5) Nyalakan dashboard kit asli di 127.0.0.1:7691
mkdir -p kantor/catatan
if curl -sf -o /dev/null http://127.0.0.1:7691/ 2>/dev/null; then
  echo "ℹ Dashboard sudah berjalan di http://127.0.0.1:7691"
else
  ( cd kantor && KANTOR="$DIR/kantor" KIT="$DIR/kit-kantor-ai" TZ_KANTOR=Asia/Makassar \
      nohup node dashboard/server.mjs >> catatan/dashboard.log 2>&1 & echo $! > catatan/dashboard.pid )
  for _ in $(seq 1 20); do curl -sf -o /dev/null http://127.0.0.1:7691/ 2>/dev/null && break || sleep 0.5; done
  curl -sf -o /dev/null http://127.0.0.1:7691/ || gagal "Dashboard belum merespons. Cek log: $DIR/kantor/catatan/dashboard.log"
  echo "✅ Dashboard kit asli berjalan: http://127.0.0.1:7691 (buka di browser PC ini, masuk pakai password tadi)"
fi

echo
echo "Kantor Royan Labs (kit asli) siap di mesin ini: http://127.0.0.1:7691"
echo "Data kantor: $DIR/kantor · sinkron dari GitHub: bash install.sh --sinkron"
