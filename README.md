# Ubuntu SSH via GitHub Actions

Konfigurasi GitHub Actions ([ubuntu-ssh.yml](.github/workflows/ubuntu-ssh.yml)) untuk menjalankan server Ubuntu dengan OpenSSH di **port 22**, login **root**, password uji coba, serta dukungan SSH key.

## Detail Akses Default

- **Username**: `root`
- **Port Internal SSHD**: `22`
- **Password**: `reRe2345@#$@#$E`
- **SSH Key**:
  - Jika Anda mengisi GitHub Secret `SSH_PUBLIC_KEY`, public key tersebut otomatis ditambahkan ke `/root/.ssh/authorized_keys` sehingga Anda bisa login tanpa password.
  - Keypair internal `/root/.ssh/id_ed25519` juga otomatis dibuat di server untuk kebutuhan SSH/Git dari dalam runner.

> **Catatan Keamanan**: Karena password ditulis langsung di file workflow untuk uji coba, jangan gunakan konfigurasi ini untuk data sensitif atau repositori publik jangka panjang. Untuk penggunaan lebih aman, gunakan `SSH_PUBLIC_KEY` dan repositori **Private**.

## Pilihan Metode Akses (`tunnel_method`)

Runner bawaan GitHub Actions berada di balik firewall/NAT sehingga IP publiknya tidak bisa langsung diakses dari luar di port 22. Karena itu tersedia beberapa opsi saat menjalankan workflow:

1. **`bore` (Default — Tanpa Akun)**
   - Langsung mem-forward `localhost:22` ke `bore.pub:<port>`.
   - Lihat log step **Start Bore Tunnel** untuk melihat perintah `ssh root@bore.pub -p <port>`.

2. **`tailscale` (Akses Langsung Port 22)**
   - Menghubungkan runner ke jaringan Tailscale Anda sehingga bisa diakses langsung di **port 22**:
     ```bash
     ssh root@<IP_TAILSCALE> -p 22
     ```
   - Wajib mengisi Secret **`TS_AUTHKEY`** di *Repository Settings → Secrets and variables → Actions*.

3. **`ngrok`**
   - Mem-forward `localhost:22` melalui Ngrok TCP tunnel.
   - Wajib mengisi Secret **`NGROK_AUTHTOKEN`**.

4. **`none`**
   - Tanpa tunnel (cocok jika menggunakan **self-hosted runner** yang memang sudah punya akses langsung ke port 22).

## Cara Menjalankan

1. Push repositori ini ke GitHub (disarankan **Private Repository**).
2. Buka tab **Actions** → pilih **Ubuntu SSH Server** → klik **Run workflow**.
3. Pilih versi Ubuntu (`ubuntu-24.04` atau `ubuntu-22.04`), metode tunnel, dan durasi maksimal (menit).
4. Buka log job yang berjalan untuk melihat alamat dan perintah `ssh`.
5. Untuk menghentikan sesi SSH lebih cepat dari dalam terminal SSH, jalankan:
   ```bash
   touch /tmp/stop-ssh
   ```
