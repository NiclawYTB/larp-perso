# Ma version de larp (GTA VI sur RX 6650 XT)

- `main` : le code exact de la version installée sur le PC (dossier `larp-amd-4.6.1-qualite`).
- `perso/config/` : mes réglages (settings.ini du jeu, options.ini, lanceurs `JOUER-qualite*.cmd`, mode jeu).
- `perso/mesures/` : les journaux de fps et de temps de la carte des dernières parties.
- `perso/HISTORIQUE-BUILDS.txt` : ce qui a été ajouté à chaque version.
- `AGENTS.md` : les consignes et le contexte pour les IA (ChatGPT/Codex, Claude…).

## Travailler depuis le téléphone

1. Dans ChatGPT (Codex) ou Claude (Claude Code sur le web ou l'appli), connecter GitHub et choisir ce dépôt.
2. Demander par exemple :
   - « Regarde les nouvelles PR de iceboerg00/larp-amd et larpcity/larp, et porte celle qui réduit le plus le travail du processeur par draw. Ouvre une pull request. »
   - « Porte LARP_FILLED_LEVELS de Androtim/MiniXS dans ce dépôt et ouvre une pull request. »
3. L'IA ouvre une pull request ici. Elle ne peut pas compiler ce projet Windows ni lancer le jeu : rien n'est
   installé tant que ce n'est pas testé sur le PC.

## Ensuite, sur le PC

Dire à Claude Code : « récupère la PR n° X de larp-perso, compile et installe-la ». Il :
1. compile, en vérifiant que le jeu est fermé ;
2. lance les tests ;
3. garde l'ancienne version en secours ;
4. mesure en jeu.

Si c'est mieux, la PR est fusionnée dans `main`.
