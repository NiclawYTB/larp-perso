# Mode jeu GTA VI (larp) : optimise le PC au lancement, remet tout comme avant a la fermeture.
#   1. ferme ce qui prend la memoire de la carte (VRAM) : logiciel AMD (~1,7 Go), SignalRGB (~0,4 Go)
#   2. alimentation : mode performances maximales le temps de jouer
#   3. libere la memoire vive en veille des autres programmes
#   4. lance le jeu (larp 4.5, priorite haute), attend sa fermeture
#   5. remet l'alimentation d'avant et rouvre le logiciel AMD et SignalRGB
param([string]$Jeu = (Join-Path (Split-Path $PSScriptRoot) 'larp-amd-4.6-test'))
$ErrorActionPreference = 'Continue'
function Ecrire($m) { Write-Host "[mode jeu] $m" -ForegroundColor Cyan }

if (Get-Process larp -ErrorAction SilentlyContinue) { Ecrire 'le jeu tourne deja.'; Start-Sleep 3; exit }

# --- etat d'avant ---
$planAvant = ((powercfg /getactivescheme) -join ' ') -replace '.*:\s*([0-9a-f-]{36}).*', '$1'
$amdAvant = [bool](Get-Process RadeonSoftware, AMDRSServ -ErrorAction SilentlyContinue)
$rgbAvant = [bool](Get-Process SignalRgb -ErrorAction SilentlyContinue)
$signalRgb = Join-Path $env:LOCALAPPDATA 'VortxEngine\SignalRgbLauncher.exe'

try {
    # --- optimisation ---
    foreach ($n in 'SignalRgb', 'SignalRgbLauncher') {
        Get-Process $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    Ecrire 'SignalRGB ferme (memoire de la carte liberee)'
    # applis inutiles pendant le jeu (pas rouvertes ensuite) : Razer Synapse, Lien avec le telephone, Stream Deck, widgets
    foreach ($n in 'RazerAppEngine', 'PhoneExperienceHost', 'CrossDeviceService', 'StreamDeck', 'Widgets', 'WidgetService', 'opera_autoupdate') {
        Get-Process $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    Ecrire 'Razer, Lien avec le telephone, Stream Deck, widgets fermes'
    $max = (powercfg /list) | Select-String 'Performances optimales|Ultimate Performance' | Select-Object -First 1
    if ($max) { $null = powercfg /setactive ([regex]::Match($max.Line, '[0-9a-f-]{36}').Value) }
    Ecrire 'alimentation : performances maximales'
    # memoire vive : vide les espaces de travail des autres programmes (ils la reprennent a la demande)
    Add-Type -Namespace W -Name P -MemberDefinition '[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr h);' -ErrorAction SilentlyContinue
    foreach ($p in Get-Process) { try { $null = [W.P]::EmptyWorkingSet($p.Handle) } catch { } }
    Ecrire 'memoire vive des autres programmes liberee'

    # --- le jeu ---
    Ecrire 'lancement du jeu...'
    # 4.7 et plus : le lanceur s'appelle launch2.ps1
    $lanceur = Join-Path $Jeu 'bin\launch.ps1'
    if (-not (Test-Path $lanceur)) { $lanceur = Join-Path $Jeu 'bin\launch2.ps1' }
    if (Test-Path (Join-Path $Jeu 'vodka.exe')) {
        # VODKA (skuza-oss/vodka) : notre lanceur a nous, rien dans son dossier
        & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'lancer-vodka.ps1') -Jeu $Jeu
    } else {
        & powershell -NoProfile -ExecutionPolicy Bypass -File $lanceur -SeriesS
    }
}
finally {
    # --- tout remettre ---
    Ecrire 'jeu ferme : remise en etat du PC'
    if ($planAvant -match '^[0-9a-f-]{36}$') { $null = powercfg /setactive $planAvant; Ecrire 'alimentation remise' }
    if ($amdAvant -and -not (Get-Process RadeonSoftware -ErrorAction SilentlyContinue)) {
        $cn = 'C:\Program Files\AMD\CNext\CNext\cncmd.exe'
        if (Test-Path $cn) { Start-Process $cn -ArgumentList 'start' -WindowStyle Hidden -ErrorAction SilentlyContinue }
        Ecrire 'logiciel AMD rouvert'
    }
    if ($rgbAvant -and (Test-Path $signalRgb) -and -not (Get-Process SignalRgb -ErrorAction SilentlyContinue)) {
        Start-Process $signalRgb -ArgumentList '--silent' -ErrorAction SilentlyContinue; Ecrire 'SignalRGB rouvert'
    }
    Ecrire 'termine.'
    Start-Sleep 3
}
