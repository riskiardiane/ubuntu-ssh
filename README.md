# Ubuntu & Debian SSH via GitHub Actions

Koleksi workflow GitHub Actions terpisah per versi **Ubuntu** dan **Debian** dengan OpenSSH di **port 22**, login **root**, password uji coba, serta dukungan SSH key.

> **Info Struktur**: GitHub Actions hanya membaca file workflow yang berada langsung di folder `.github/workflows/` (tidak mendukung subfolder seperti `.github/workflows/ubuntu/`). Karena itu setiap versi OS dibuatkan file `.yml` terpisah di `.github/workflows/` dan berbagi logika melalui `_ssh-base.yml`.

## Struktur Folder
- [ubuntu/](ubuntu/README.md) — Dokumentasi & daftar versi Ubuntu
- [debian/](debian/README.md) — Dokumentasi & daftar versi Debian
- [other-linux/](other-linux/README.md) — Dokumentasi & daftar distro Linux lainnya
- [windows/](windows/README.md) — Script PowerShell (`setup-ssh.ps1`, `start-tunnel.ps1`) & daftar versi Windows Server

## Daftar Workflow Installer

### Windows Server
- [windows-2025.yml](.github/workflows/windows-2025.yml) — Windows Server 2025 (Native Runner)
- [windows-2022.yml](.github/workflows/windows-2022.yml) — Windows Server 2022 (Native Runner)

### Ubuntu
- [ubuntu-24.04.yml](.github/workflows/ubuntu-24.04.yml) — Ubuntu 24.04 LTS (Noble, Native Runner)
- [ubuntu-22.04.yml](.github/workflows/ubuntu-22.04.yml) — Ubuntu 22.04 LTS (Jammy, Native Runner)
- [ubuntu-24.10.yml](.github/workflows/ubuntu-24.10.yml) — Ubuntu 24.10 (Oracular, Container Port 22)
- [ubuntu-20.04.yml](.github/workflows/ubuntu-20.04.yml) — Ubuntu 20.04 LTS (Focal, Container Port 22)

### Debian
- [debian-13.yml](.github/workflows/debian-13.yml) — Debian 13 (Trixie, Container Port 22)
- [debian-12.yml](.github/workflows/debian-12.yml) — Debian 12 (Bookworm, Container Port 22)
- [debian-11.yml](.github/workflows/debian-11.yml) — Debian 11 (Bullseye, Container Port 22)

### Distro Linux Lainnya
- [kali-rolling.yml](.github/workflows/kali-rolling.yml) — Kali Linux Rolling (`apt-get`)
- [alpine-3.21.yml](.github/workflows/alpine-3.21.yml) — Alpine Linux 3.21 (`apk`)
- [rocky-9.yml](.github/workflows/rocky-9.yml) — Rocky Linux 9 (`dnf`)
- [almalinux-9.yml](.github/workflows/almalinux-9.yml) — AlmaLinux 9 (`dnf`)
- [fedora-41.yml](.github/workflows/fedora-41.yml) — Fedora 41 (`dnf`)
- [archlinux.yml](.github/workflows/archlinux.yml) — Arch Linux Latest (`pacman`)

## Detail Akses Default

- **Username**: `root`
- **Port Internal SSHD**: `22`
- **Password**: `reRe2345@#$@#$E`
- **SSH Key**:
  - Jika mengisi GitHub Secret `SSH_PUBLIC_KEY`, public key otomatis ditambahkan ke `/root/.ssh/authorized_keys`.
  - Keypair `/root/.ssh/id_ed25519` otomatis dibuat di dalam OS.

## Pilihan Tunnel (`tunnel_method`)

1. **`pinggy` (Default — Tanpa Akun, Port 443)**: Otomatis menampilkan `Via IP : ssh root@<IP> -p <PORT>` di log.
2. **`bore` (Tanpa Akun)**: Forward port 22 via `bore.pub`.
3. **`tailscale` (Direct Port 22)**: Akses langsung IP Tailscale di port `22` (butuh secret `TS_AUTHKEY`).
4. **`ngrok`**: TCP tunnel via Ngrok (butuh secret `NGROK_AUTHTOKEN`).
5. **`none`**: Tanpa tunnel (untuk self-hosted runner).

## Cara Menjalankan

1. Buka tab **Actions** di GitHub repository Anda.
2. Pilih OS & versi yang diinginkan di panel kiri (misal **Debian 12 (Bookworm) SSH** atau **Ubuntu 24.04 (Noble) SSH**).
3. Klik **Run workflow** → pilih `tunnel_method` & durasi → **Run workflow**.
4. Cek log step tunnel untuk menyalin perintah `ssh root@<IP> -p <PORT>`.
5. Untuk menghentikan sesi lebih cepat dari dalam terminal SSH:
   ```bash
   touch /tmp/stop-ssh
   ```
