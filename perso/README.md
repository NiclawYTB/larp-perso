# Ma version de larp (GTA VI sur RX 6650 XT)

- `main` : le code exact de la version installée sur le PC (dossier `larp-amd-4.5.1-stable`, lanceur
  `JOUER-STABLE-4.5.1.cmd`). Base : larp-amd **4.5.1**, la dernière sans flashs de lumière sur ce PC.
- `ancien-4.6.1-qualite` : l'ancienne base 4.6.1 et ses ajouts (archive, à ne plus utiliser).
- `perso/config/` : mes réglages (settings.ini du jeu, options.ini, launch.ps1, lanceur, mode jeu).
- `perso/mesures/` : les journaux de fps des dernières parties.
- `perso/HISTORIQUE-BUILDS.txt` : ce qui a été essayé, ce qui a marché et ce qui a planté.
- `AGENTS.md` : les consignes et le contexte pour les IA (ChatGPT/Codex, Claude…).

## Travailler depuis le téléphone

1. Dans ChatGPT (Codex) ou Claude (Claude Code sur le web ou l'appli), connecter GitHub et choisir ce dépôt.
2. Demander par exemple :
   - « Lis AGENTS.md. Regarde les nouvelles PR de larpcity/larp qui réduisent le travail du processeur par
     draw, et porte la meilleure sur main (4.5.1) sans toucher larp-shader ni shaders. Ouvre une pull request. »
3. L'IA ouvre une pull request ici. Elle ne peut pas compiler ce projet Windows ni lancer le jeu : rien n'est
   installé tant que ce n'est pas testé sur le PC.

## Ensuite, sur le PC

Dire à Claude Code : « récupère la PR n° X de larp-perso, compile et installe-la ». Il :
1. compile, en vérifiant que le jeu est fermé ;
2. lance les tests ;
3. garde l'ancienne version en secours ;
4. mesure en jeu.

Si c'est mieux, la PR est fusionnée dans `main`.
