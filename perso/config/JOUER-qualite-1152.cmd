@echo off
rem Version 4.6.1-qualite rendue en 1152x656 (0.6 de la sortie) : un cran au-dessus de JOUER-qualite-960.cmd ; la carte avait ~40 % de marge en 960x544.
set GTA6_RENDER_SCALE=0.6
start "Mode jeu GTA VI (4.6.1 qualite 1152)" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\mode-jeu.ps1" -Jeu "%~dp0larp-amd-4.6.1-qualite"
