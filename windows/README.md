# Windows Server SSH Installers

Folder ini berisi script PowerShell untuk mengaktifkan OpenSSH Server (`sshd` port 22), user `root` (grup `Administrators`), dan tunnel pada Windows Runner:

- `setup-ssh.ps1` — Instalasi & konfigurasi OpenSSH Server, user `root`, firewall port `22`, dan `administrators_authorized_keys`.
- `start-tunnel.ps1` — Menjalankan tunnel (`pinggy`, `bore`, `ngrok`, `none`) dan menampilkan IPv4 + port di log.

Workflow GitHub Actions:
- **Windows Server 2022** → [windows-2022.yml](../.github/workflows/windows-2022.yml)
- **Windows Server 2025** → [windows-2025.yml](../.github/workflows/windows-2025.yml)
