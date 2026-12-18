# Instal Kit Kantor Royan Labs (berlisensi)

Pemasang publik, kit-nya berlisensi. Skrip ini memasang dashboard kit kantor
AI yang sesungguhnya untuk pemilik lisensi yang sah.

## Cara instal (satu baris di terminal)

Syarat: `node`, `git`, `gh`, `curl`, `tar`, dan `gh auth login` dengan akun
GitHub pemilik lisensi (akses ke repo private kit adalah bukti lisensinya;
tanpa akses itu unduhan kit ditolak dan pemasangan berhenti).

```bash
curl -fsSL https://raw.githubusercontent.com/Ariefroyan/royan-labs-install/main/install.sh | bash
```

Skrip mengunduh konfigurasi kantor dan kit asli dari repo private pemilik
lisensi (dicek SHA256), merakit folder kantor, membuat password dashboard
bawaan kit, lalu menyalakannya di http://127.0.0.1:7691.

## Lisensi

Lisensi kit disimpan dan dipegang oleh owner (tidak dipublikasikan di repo ini).
Pemasangan hanya untuk pemilik lisensi yang sah yang memiliki akses ke repo
private kit; kit berlisensi pemakaian internal pemilik sendiri, jangan dijual
atau disebar ulang.
