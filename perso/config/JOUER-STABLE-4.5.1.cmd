@echo off
rem VERSION STABLE : larp-amd 4.5.1 OFFICIELLE (iceboerg, 6 dec.), sans aucune modif a nous, avec tes reglages du 7 dec. au soir
rem (rendu 1152x656 via LARP_UPSCALER_SCALE=0.6 dans bin\launch.ps1, nettete 0.7, volumetrie low, ombres dynamiques RT off). Derniere version sans les flashs de lumiere.
rem Ajouts : DualSense et priorite haute seulement. Exe officiel 4.5.1. Sauvegardes copiees depuis la 4.6.1-qualite le 13 dec.
rem 1er lancement : traduction de tous les shaders (environ 25 min), ensuite demarrage rapide.
start "Mode jeu GTA VI (4.5.1 stable)" /min powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\mode-jeu.ps1" -Jeu "%~dp0larp-amd-4.5.1-stable"
