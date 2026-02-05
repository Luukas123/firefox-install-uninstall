param(
    [switch]$I,   # Install
    [switch]$R    # Remove
)

if (-not ($I -or $R)) {
    Write-Host "Käyttö:"
    Write-Host "  -I  = Asenna Firefox"
    Write-Host "  -R  = Poista Firefox"
    Exit 1
}

# ==========================================
# Haetaan asennetut ohjelmat
# ==========================================
$ohjelmat = Get-ItemProperty `
HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, `
HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* `
-ErrorAction SilentlyContinue |
Select DisplayName, UninstallString, PSChildName, InstallLocation

# ==========================================
# POISTO
# ==========================================
function Remove-Firefox {

    Write-Host "Poistetaan Firefox..."

    foreach ($ohjelma in $ohjelmat) {
        if ($ohjelma.DisplayName -and $ohjelma.DisplayName -like "*Mozilla Firefox*") {

            Write-Host "Firefox löytyi: $($ohjelma.DisplayName)"

            # Firefox uninstall helper
            if ($ohjelma.InstallLocation) {
                $helper = Join-Path $ohjelma.InstallLocation "uninstall\helper.exe"
                if (Test-Path $helper) {
                    Start-Process $helper -ArgumentList "-ms" -Wait
                }
            }

            # MSI uninstall
            if ($ohjelma.UninstallString -match "msiexec") {
                Start-Process "msiexec.exe" -ArgumentList "/x $($ohjelma.PSChildName) /qn" -Wait
            }

            # Fallback
            elseif ($ohjelma.UninstallString) {
                Start-Process $ohjelma.UninstallString -ArgumentList "-ms" -Wait
            }
        }
    }

    # ===============================
    # Poista profiilit
    # ===============================
    $profilePaths = @(
        "$env:APPDATA\Mozilla\Firefox",
        "$env:LOCALAPPDATA\Mozilla\Firefox"
    )

    foreach ($path in $profilePaths) {
        if (Test-Path $path) {
            Write-Host "Poistetaan profiilit: $path"
            Remove-Item -Path $path -Recurse -Force
        }
    }

    # ===============================
    # Poista rekisterit
    # ===============================
    $regPaths = @(
        "HKLM:\Software\Mozilla",
        "HKCU:\Software\Mozilla",
        "HKLM:\Software\WOW6432Node\Mozilla"
    )

    foreach ($reg in $regPaths) {
        if (Test-Path $reg) {
            Write-Host "Poistetaan rekisteriavain: $reg"
            Remove-Item -Path $reg -Recurse -Force
        }
    }

    Write-Host "Firefox poistettu kokonaan."
}

# ==========================================
# ASENNUS
# ==========================================
function Install-Firefox {

    $installer = "C:\Users\Luukas\Downloads\Firefox Installer.exe"

    if (-not (Test-Path $installer)) {
        Write-Host "Asennustiedostoa ei löytynyt!"
        Exit 1
    }

    Write-Host "Asennetaan Firefox..."
    Start-Process $installer -ArgumentList "-ms" -Wait
    Write-Host "Firefox asennettu."
}

# ==========================================
# SUORITUS
# ==========================================
if ($R) {
    Remove-Firefox
}

if ($I) {
    Install-Firefox
}

