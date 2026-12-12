# Adds the cascadia-orchestrator SSH public key so the Mac can log in by key.
# Public key only (safe to be public). Idempotent. Run:  irm https://raw.githubusercontent.com/t8/b/main/k.ps1 | iex
$ErrorActionPreference = 'Continue'
$k = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAJIkJVfHYFjQsKYJl9vx4gn/tXa/tzMLVHkE/ORrfA3 cascadia-orchestrator'

# 1) per-user file (used by sshd for NON-admin accounts)
$d = "$env:USERPROFILE\.ssh"; $uf = "$d\authorized_keys"
New-Item -ItemType Directory -Path $d -Force | Out-Null
if (@(Get-Content $uf -ErrorAction SilentlyContinue) -notcontains $k) { Add-Content -Path $uf -Value $k -Encoding ascii }

# 2) admin file (used by sshd for accounts in the Administrators group)
$af = "$env:ProgramData\ssh\administrators_authorized_keys"
New-Item -ItemType File -Path $af -Force | Out-Null
if (@(Get-Content $af -ErrorAction SilentlyContinue) -notcontains $k) { Add-Content -Path $af -Value $k -Encoding ascii }
# sshd StrictModes: this file must be OWNED by Administrators/SYSTEM and writable only by them
icacls $af /setowner "BUILTIN\Administrators" | Out-Null
icacls $af /inheritance:r /grant "BUILTIN\Administrators:F" /grant "SYSTEM:F" | Out-Null

Write-Host "OK. user file: $uf" -ForegroundColor Green
Write-Host "OK. admin file: $af" -ForegroundColor Green
Write-Host "--- admin file permissions ---"
icacls $af
Write-Host "--- admin file content ---"
Get-Content $af
