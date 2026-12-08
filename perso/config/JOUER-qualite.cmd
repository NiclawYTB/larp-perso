@echo off
rem Version 4.6.1-qualite : rendu a 0.45 de la sortie (864x480), textures mip -1.
rem Precedent reglage (768x432) : JOUER-qualite-768.cmd ; le plus fluide (640x368) : JOUER-qualite-fluide.cmd.
rem GTA6_RENDER_SCALE : launch.ps1 la passe en LARP_UPSCALER_SCALE (il efface les LARP_* venus de dehors).
set GTA6_RENDER_SCALE=0.45
start "Mode jeu GTA VI (4.6.1 qualite)" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\mode-jeu.ps1" -Jeu "%~dp0larp-amd-4.6.1-qualite"
