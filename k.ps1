# Installs the cascadia-orchestrator public key AND self-diagnoses why key auth may fail.
# Public key only. Run:  irm https://raw.githubusercontent.com/t8/b/main/k.ps1 | iex
$ErrorActionPreference = 'Continue'
$k = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAJIkJVfHYFjQsKYJl9vx4gn/tXa/tzMLVHkE/ORrfA3 cascadia-orchestrator'
Write-Host "===== HOST =====";    hostname
Write-Host "===== WHOAMI ====="; whoami
Write-Host "===== ADMIN-GROUP MEMBER? =====" ; (whoami /groups | Select-String 'S-1-5-32-544') -ne $null
Write-Host "===== ELEVATED TOKEN? ====="; ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

$d = "$env:USERPROFILE\.ssh"; $uf = "$d\authorized_keys"
New-Item -ItemType Directory -Path $d -Force | Out-Null
if (@(Get-Content $uf -ErrorAction SilentlyContinue) -notcontains $k) { Add-Content -Path $uf -Value $k -Encoding ascii }
$af = "$env:ProgramData\ssh\administrators_authorized_keys"
New-Item -ItemType File -Path $af -Force | Out-Null
if (@(Get-Content $af -ErrorAction SilentlyContinue) -notcontains $k) { Add-Content -Path $af -Value $k -Encoding ascii }
Write-Host "===== SETOWNER ====="; icacls $af /setowner "BUILTIN\Administrators"
Write-Host "===== SETPERMS ====="; icacls $af /inheritance:r /grant "BUILTIN\Administrators:F" /grant "SYSTEM:F"

Write-Host "===== ADMIN FILE PERMS ====="; icacls $af
Write-Host "===== ADMIN FILE CONTENT ====="; Get-Content $af
Write-Host "===== PER-USER FILE PERMS ====="; icacls $uf
Write-Host "===== PER-USER FILE CONTENT ====="; Get-Content $uf
Write-Host "===== SSHD SERVICE ====="; (Get-Service sshd).Status
Write-Host "===== SSHD_CONFIG (auth-relevant) ====="
Get-Content "$env:ProgramData\ssh\sshd_config" | Select-String -Pattern 'PubkeyAuth','AuthorizedKeysFile','^\s*Match','AllowUsers','AllowGroups','DenyUsers','DenyGroups','PasswordAuth'
Write-Host "===== DONE ====="
