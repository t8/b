# Adds the cascadia-orchestrator SSH public key for this box, so the Mac can log in by key.
# Public key only (safe to be public). Idempotent. Run:  irm https://raw.githubusercontent.com/t8/b/main/k.ps1 | iex
$ErrorActionPreference = 'Stop'
$k = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAJIkJVfHYFjQsKYJl9vx4gn/tXa/tzMLVHkE/ORrfA3 cascadia-orchestrator'
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($admin) {
    $f = "$env:ProgramData\ssh\administrators_authorized_keys"
    New-Item -ItemType File -Path $f -Force | Out-Null
    $cur = @(Get-Content $f -ErrorAction SilentlyContinue)
    if ($cur -notcontains $k) { Add-Content -Path $f -Value $k -Encoding ascii }
    icacls $f /inheritance:r /grant 'Administrators:F' /grant 'SYSTEM:F' | Out-Null
} else {
    $d = "$env:USERPROFILE\.ssh"; $f = "$d\authorized_keys"
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    $cur = @(Get-Content $f -ErrorAction SilentlyContinue)
    if ($cur -notcontains $k) { Add-Content -Path $f -Value $k -Encoding ascii }
}
Write-Host "OK: key written to $f  (admin=$admin)" -ForegroundColor Green
Write-Host "--- current authorized_keys ---"
Get-Content $f
