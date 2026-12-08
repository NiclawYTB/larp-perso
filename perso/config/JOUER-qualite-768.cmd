@echo off
rem Version 4.6.1-qualite rendue en 768x432 (0.4 de la sortie) : le reglage joue le 2026-12-08 au soir.
set GTA6_RENDER_SCALE=0.4
start "Mode jeu GTA VI (4.6.1 qualite 768)" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\mode-jeu.ps1" -Jeu "%~dp0larp-amd-4.6.1-qualite"
