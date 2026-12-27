param(
    [Parameter(Mandatory=$true)][string]$TunnelMethod,
    [Parameter(Mandatory=$true)][string]$OsLabel
)

$ErrorActionPreference = "Stop"

function Resolve-IPv4($hostname) {
    try {
        $rec = Resolve-DnsName -Name $hostname -Type A -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($rec -and $rec.IPAddress) { return $rec.IPAddress }
    } catch {}
    try {
        $rec = Resolve-DnsName -Name $hostname -Type A -Server 1.1.1.1 -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($rec -and $rec.IPAddress) { return $rec.IPAddress }
    } catch {}
    return $null
}

if ($TunnelMethod -eq 'pinggy') {
    $logOut = "$env:TEMP\pinggy-out.log"
    $logErr = "$env:TEMP\pinggy-err.log"
    Remove-Item $logOut, $logErr -Force -ErrorAction SilentlyContinue

    python -m pip install -q pywinpty
    $pyScript = @"
import re, time, winpty
proc = winpty.PtyProcess.spawn('ssh.exe -tt -p 443 -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL -o ServerAliveInterval=30 -R0:localhost:22 tcp@a.pinggy.io')
with open(r'$logOut', 'w', encoding='utf-8', buffering=1) as out:
    while proc.isalive():
        try:
            data = proc.read(4096)
            if data:
                out.write(data)
                out.flush()
                if 'password:' in data.lower():
                    proc.write('\r\n')
        except EOFError:
            break
        except Exception:
            time.sleep(0.2)
"@
    $pyFile = "$env:TEMP\run_pinggy.py"
    Set-Content -Path $pyFile -Value $pyScript -Encoding UTF8
    Start-Process -FilePath "python.exe" -ArgumentList @($pyFile) -WindowStyle Hidden

    $tcpUrl = $null
    for ($i = 0; $i -lt 25; $i++) {
        $combined = ""
        if (Test-Path $logOut) { $combined += (Get-Content $logOut -Raw -ErrorAction SilentlyContinue) }
        if (Test-Path $logErr) { $combined += "`n" + (Get-Content $logErr -Raw -ErrorAction SilentlyContinue) }
        $clean = [regex]::Replace($combined, '\x1b\[[0-9;]*[a-zA-Z]', '')
        if ($clean -match 'tcp://([a-zA-Z0-9.-]+):([0-9]+)') {
            $tcpUrl = $Matches[0]
            $hostName = $Matches[1]
            $port = $Matches[2]
            break
        }
        Start-Sleep -Seconds 1
    }

    if (-not $tcpUrl) {
        Write-Host "=== Pinggy Output ==="
        if (Test-Path $logOut) { Get-Content $logOut }
        if (Test-Path $logErr) { Get-Content $logErr }
        throw "Gagal mendapatkan URL TCP dari pinggy."
    }

    $ip = Resolve-IPv4 $hostName
    Write-Host "========================================================"
    Write-Host "OS         : $OsLabel"
    if ($ip) {
        Write-Host "Via IP     : ssh root@$ip -p $port"
    }
    Write-Host "Via Domain : ssh root@$hostName -p $port"
    Write-Host "Port       : $port (Internal SSHD: 22)"
    Write-Host 'Username   : root'
    Write-Host 'Password   : reRe2345@#$@#$E'
    Write-Host 'Stop Job   : New-Item C:\stop-ssh.txt -ItemType File'
    Write-Host "========================================================"
}
elseif ($TunnelMethod -eq 'bore') {
    $boreZip = "$env:TEMP\bore.zip"
    Invoke-WebRequest -Uri "https://github.com/ekzhang/bore/releases/download/v0.5.2/bore-v0.5.2-x86_64-pc-windows-msvc.zip" -OutFile $boreZip
    Expand-Archive -Path $boreZip -DestinationPath "$env:TEMP\bore" -Force
    $boreExe = "$env:TEMP\bore\bore.exe"
    $logOut = "$env:TEMP\bore-out.log"
    $logErr = "$env:TEMP\bore-err.log"
    Start-Process -FilePath $boreExe -ArgumentList @("local", "22", "--to", "bore.pub") -RedirectStandardOutput $logOut -RedirectStandardError $logErr -NoNewWindow

    $port = $null
    for ($i = 0; $i -lt 15; $i++) {
        $combined = ""
        if (Test-Path $logOut) { $combined += (Get-Content $logOut -Raw -ErrorAction SilentlyContinue) }
        if (Test-Path $logErr) { $combined += "`n" + (Get-Content $logErr -Raw -ErrorAction SilentlyContinue) }
        if ($combined -match 'listening at [^:]+:([0-9]+)') {
            $port = $Matches[1]
            break
        }
        Start-Sleep -Seconds 1
    }

    if (-not $port) { throw "Gagal mendapatkan port dari bore.pub." }
    $ip = Resolve-IPv4 "bore.pub"
    Write-Host "========================================================"
    Write-Host "OS         : $OsLabel"
    if ($ip) { Write-Host "Via IP     : ssh root@$ip -p $port" }
    Write-Host "Via Domain : ssh root@bore.pub -p $port"
    Write-Host "Port       : $port (Internal SSHD: 22)"
    Write-Host 'Username   : root'
    Write-Host 'Password   : reRe2345@#$@#$E'
    Write-Host 'Stop Job   : New-Item C:\stop-ssh.txt -ItemType File'
    Write-Host "========================================================"
}
elseif ($TunnelMethod -eq 'ngrok') {
    if ([string]::IsNullOrWhiteSpace($env:NGROK_AUTHTOKEN)) {
        throw "Secret NGROK_AUTHTOKEN belum diisi."
    }
    $ngrokZip = "$env:TEMP\ngrok.zip"
    Invoke-WebRequest -Uri "https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-windows-amd64.zip" -OutFile $ngrokZip
    Expand-Archive -Path $ngrokZip -DestinationPath "$env:TEMP\ngrok" -Force
    $ngrokExe = "$env:TEMP\ngrok\ngrok.exe"
    & $ngrokExe config add-authtoken $env:NGROK_AUTHTOKEN
    Start-Process -FilePath $ngrokExe -ArgumentList @("tcp", "22") -NoNewWindow
    Start-Sleep -Seconds 5

    $tunnels = Invoke-RestMethod -Uri "http://127.0.0.1:4040/api/tunnels"
    $publicUrl = ($tunnels.tunnels | Select-Object -First 1).public_url
    if ($publicUrl -match 'tcp://([^:]+):([0-9]+)') {
        $hostName = $Matches[1]
        $port = $Matches[2]
        $ip = Resolve-IPv4 $hostName
        Write-Host "========================================================"
        Write-Host "OS         : $OsLabel"
        if ($ip) { Write-Host "Via IP     : ssh root@$ip -p $port" }
        Write-Host "Via Domain : ssh root@$hostName -p $port"
        Write-Host "Port       : $port (Internal SSHD: 22)"
        Write-Host 'Username   : root'
        Write-Host 'Password   : reRe2345@#$@#$E'
        Write-Host 'Stop Job   : New-Item C:\stop-ssh.txt -ItemType File'
        Write-Host "========================================================"
    }
}
elseif ($TunnelMethod -eq 'none') {
    Write-Host "========================================================"
    Write-Host "OS         : $OsLabel"
    Write-Host "OpenSSH Server aktif di port 22."
    Write-Host 'Username   : root'
    Write-Host 'Password   : reRe2345@#$@#$E'
    Write-Host "========================================================"
}
