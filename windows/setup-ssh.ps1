$ErrorActionPreference = "Stop"

Write-Host "=== Installing & Configuring OpenSSH Server on Windows ==="

$capability = Get-WindowsCapability -Online | Where-Object Name -like 'OpenSSH.Server*'
if ($capability.State -ne 'Installed') {
    Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
}

# Create local user 'root' in Administrators group with requested password
$pw = 'reRe2345@#$@#$E'
$secPw = ConvertTo-SecureString $pw -AsPlainText -Force
$existingUser = Get-LocalUser -Name 'root' -ErrorAction SilentlyContinue
if ($existingUser) {
    Set-LocalUser -Name 'root' -Password $secPw
} else {
    New-LocalUser -Name 'root' -Password $secPw -FullName 'Root SSH User' -PasswordNeverExpires -AccountNeverExpires
}

$admins = Get-LocalGroupMember -Group 'Administrators' -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '*\root' }
if (-not $admins) {
    Add-LocalGroupMember -Group 'Administrators' -Member 'root'
}

# Ensure sshd service starts once to generate default config & host keys
Start-Service sshd
Set-Service -Name sshd -StartupType Automatic

$sshdConfigPath = 'C:\ProgramData\ssh\sshd_config'
$config = Get-Content $sshdConfigPath -Raw
$config = $config -replace '(?m)^#?Port\s+.*$', 'Port 22'
$config = $config -replace '(?m)^#?PasswordAuthentication\s+.*$', 'PasswordAuthentication yes'
$config = $config -replace '(?m)^#?PubkeyAuthentication\s+.*$', 'PubkeyAuthentication yes'
Set-Content -Path $sshdConfigPath -Value $config -Encoding UTF8

# Setup SSH public key if provided
$pubKey = $env:SSH_PUBLIC_KEY
if (-not [string]::IsNullOrWhiteSpace($pubKey)) {
    $authKeysPath = 'C:\ProgramData\ssh\administrators_authorized_keys'
    Add-Content -Path $authKeysPath -Value $pubKey -Encoding UTF8
    icacls.exe $authKeysPath /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F" | Out-Null
    Write-Host "SSH Public Key ditambahkan ke $authKeysPath"
}

# Allow Port 22 in Windows Firewall
if (-not (Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null
}

Restart-Service sshd
Get-NetTCPConnection -LocalPort 22 -State Listen | Format-Table LocalAddress, LocalPort, State
