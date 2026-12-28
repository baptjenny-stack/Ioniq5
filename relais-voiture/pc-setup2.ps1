$ErrorActionPreference = 'Stop'
Start-Transcript -Path 'C:\Users\kme88\.vibe\scratch\1a832fad-8b6e-4a41-a054-75c66aa33bbc\car-relais\pc-setup2-transcript.log' -Force
try {
  Write-Output '== 1. Extraction OpenSSH portable'
  Expand-Archive -Path 'C:\Users\kme88\.vibe\scratch\1a832fad-8b6e-4a41-a054-75c66aa33bbc\car-relais\OpenSSH-Win64.zip' -DestinationPath 'C:\Program Files\OpenSSH' -Force
  Write-Output 'extrait vers C:\Program Files\OpenSSH\OpenSSH-Win64'
  $base = 'C:\Program Files\OpenSSH\OpenSSH-Win64'

  Write-Output '== 2. Enregistrement services sshd'
  & "$base\install-sshd.ps1"

  Write-Output '== 3. Cles dhote'
  New-Item -ItemType Directory -Force -Path 'C:\ProgramData\ssh' | Out-Null
  Copy-Item "$base\sshd_config_default" 'C:\ProgramData\ssh\sshd_config' -Force
  & "$base\ssh-keygen.exe" -A

  Write-Output '== 4. Pare-feu'
  if (-not (Get-NetFirewallRule -Name 'sshd-in' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name 'sshd-in' -DisplayName 'OpenSSH Server - relais voiture' -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow | Out-Null
    Write-Output 'regle pare-feu creee (sshd-in)'
  } else { Write-Output 'regle pare-feu deja presente' }

  Write-Output '== 5. Compte cartunnel'
  $chars = (48..57) + (65..90) + (97..122)
  $pw = -join($chars | Get-Random -Count 24 | ForEach-Object {[char]$_})
  if (-not (Get-LocalUser -Name 'cartunnel' -ErrorAction SilentlyContinue)) {
    net user cartunnel $pw /add /fullname:"Relais voiture (tunnel)" /passwordchg:no /y | Out-Null
    Write-Output 'compte cartunnel cree (mot de passe aleatoire non affiche - auth par cle uniquement)'
  } else { Write-Output 'compte cartunnel existe deja' }
  Set-LocalUser -Name cartunnel -PasswordNeverExpires $true

  Write-Output '== 6. authorized_keys'
  New-Item -ItemType Directory -Force -Path 'C:\Users\cartunnel\.ssh' | Out-Null
  Copy-Item 'C:\Users\kme88\.vibe\scratch\1a832fad-8b6e-4a41-a054-75c66aa33bbc\car-relais\cartunnel_authorized_keys' 'C:\Users\cartunnel\.ssh\authorized_keys' -Force
  icacls 'C:\Users\cartunnel\.ssh\authorized_keys' /inheritance:r /grant 'SYSTEM:F' /grant 'cartunnel:R'
  icacls 'C:\Users\cartunnel\.ssh' /inheritance:r /grant 'SYSTEM:F' /grant 'cartunnel:F'

  Write-Output '== 7. sshd_config (mot de passe desactive, en tete de fichier)'
  $cfg = 'C:\ProgramData\ssh\sshd_config'
  $lines = Get-Content $cfg | Where-Object { $_ -notmatch '^\s*(PasswordAuthentication|PubkeyAuthentication)\s' }
  $head = @('PasswordAuthentication no', 'PubkeyAuthentication yes')
  Set-Content -Path $cfg -Value ($head + $lines) -Encoding ascii

  Write-Output '== 8. Demarrage service'
  Set-Service -Name sshd -StartupType 'Automatic'
  Start-Service sshd

  Write-Output '== 9. Verification'
  Get-Service sshd | Format-List Name,Status,StartType
  netstat -ano | Select-String ':22\s' | Select-String 'LISTENING'
  Write-Output 'SETUP-OK'
} catch {
  Write-Output "ERREUR: $_"
}
Stop-Transcript
