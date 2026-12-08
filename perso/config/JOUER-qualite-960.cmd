@echo off
rem Version 4.6.1-qualite rendue en 960x544 (0.5 de la sortie, le mode performance) : essai, plus net mais plus lourd que JOUER-qualite.cmd (864x480).
set GTA6_RENDER_SCALE=0.5
start "Mode jeu GTA VI (4.6.1 qualite 960)" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\mode-jeu.ps1" -Jeu "%~dp0larp-amd-4.6.1-qualite"
