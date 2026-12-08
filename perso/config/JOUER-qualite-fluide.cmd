@echo off
rem Version 4.6.1-qualite avec le rendu ultra performance habituel (640x368) : si JOUER-qualite.cmd est trop lent.
start "Mode jeu GTA VI (4.6.1 qualite, fluide)" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\mode-jeu.ps1" -Jeu "%~dp0larp-amd-4.6.1-qualite"
