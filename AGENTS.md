# Consignes pour les agents (Codex, Claude, etc.)

Ce dépôt est une version personnelle de **larp**, la couche qui fait tourner la version Xbox Series de
GTA VI sur PC (D3D12). Elle est basée sur **iceboerg00/larp-amd 4.6.1** (la version AMD), avec des
pull requests d'autres forks ajoutées par-dessus. La branche `main` correspond à ce qui tourne
réellement sur le PC du propriétaire.

Le propriétaire est francophone : **écris les descriptions de PR en français**, simplement, en disant le
gain attendu et le risque.

## Le PC cible

| Pièce | Détail |
|---|---|
| Carte graphique | AMD Radeon RX 6650 XT 8 Go (RDNA 2, shaders en wave64), Resizable BAR actif |
| Processeur | AMD Ryzen 5 5600 (6 cœurs / 12 threads, tous identiques) |
| Mémoire | 32 Go DDR4 3600 |
| Système | Windows 11, écran 1920x1080 |
| Jeu | mode Series S, 30 fps visés, FSR 4 (upscaler), rendu interne fixé par `LARP_UPSCALER_SCALE` |

Réglages actuels : `perso/config/` (settings.ini du jeu, options.ini de larp, lanceurs).

## Où on en est (mesures du 2026-12-08, voir `perso/mesures/`)

| Rendu | Médiane générale | Ville dense (>7000 draws) médiane | 10 % les plus lents |
|---|---|---|---|
| 960x544 | 28,5 fps | 25,1 fps | 20,4 fps |
| 1152x656 | 26,0 fps | 23,6 fps | 19,4 fps |

**Diagnostic : en ville, c'est le processeur qui limite, pas la carte.**
- larp utilise environ 9,4 threads sur 12. La carte travaille 22 à 26 ms par image, alors qu'une image dure de 40 à 54 ms.
- Il y a environ 9 000 draws par image en ville. Dans le journal `LARP_CARD_TIMES`, « a submission not yet sent » vaut 8 à 10 ms par image : c'est la carte qui attend le processeur.
- Côté larp, `ExecuteCommandLists` prend environ 8 ms par image et le present environ 5 ms. On compte aussi environ 9 900 remplissages de tables de descripteurs par image.

**Priorité : réduire le coût processeur par draw dans larp.** Les fichiers concernés sont surtout dans
`crates/larp-gpu/src/` : `draw.rs`, `descriptor/`, `tablefill`, `list.rs`, `host.rs`, `queue.rs`.
Ensuite seulement, chercher de la qualité d'image à coût carte faible.

## Règles pour une pull request

1. **Une seule optimisation par PR**, petite et lisible. Pas de reformatage massif.
2. **Dis si la PR touche `crates/larp-shader/` ou `shaders/`.** Ces dossiers forment la clé du cache des
   shaders : la moindre modification impose de retraduire tous les shaders au lancement suivant (10 à
   45 minutes). Évite de les toucher sauf gain important.
3. Le code ne compile que sous Windows (MSVC, crate `windows`). Si tu n'as pas pu compiler ou lancer
   `cargo test`, **dis-le clairement** dans la PR. Le propriétaire compile et teste en jeu sur son PC.
4. Ne change pas une valeur par défaut (variables `LARP_*`, options) sans l'écrire dans la description.
5. Ne committe jamais de fichiers du jeu, de `larp.exe`, de cache de shaders ou de journaux complets.
6. Pour porter une PR d'un autre fork, indique son lien et son numéro, et garde son message de commit (`cherry-pick -x`).

## Sources où chercher des améliorations

- **iceboerg00/larp-amd** : la base AMD. Surveiller ses PR et ses releases (4.6.x).
- **larpcity/larp** (ex gamingwithhomie/larp) : l'upstream, avec beaucoup de PR de performance.
- **Androtim/MiniXS** : fork orienté faible mémoire. Il a `LARP_FILLED_LEVELS` (pas de flash noir pendant le chargement des textures) et un éclairage de secours sans RT ; aucun des deux n'est encore porté ici.
- **ByBogdy/victory-bogdy**.

Déjà inclus :
- larp-amd #832, #833 (avec son correctif d8679c06), #834, #835, #842, #720 ;
- larpcity #3785, #3629, #3043, #3700, #2226, #3951.

Le détail est dans `perso/HISTORIQUE-BUILDS.txt` et dans `git log`.

Écartés, avec la raison :

| PR | Raison |
|---|---|
| larpcity #3569 (barrières ciblées) | Lumières qui clignotent |
| larpcity #3728 | Gros, jamais testé en jeu, 6 conflits |
| larpcity #3482 | +0,9 % seulement, retraduction complète |
| larpcity #3634, #3830, #3896 | Conflits avec #834 |
| larp-amd #729, #248, #731 | Conflits |
| larp-amd #728 | Désactivé par défaut, donc sans effet |

## Mesurer

Avec `LARP_CARD_TIMES=1` (activé par `perso/config/launch.ps1`), `logs\play.log` contient :
- toutes les 5 s, la ligne d'images (`fps, ms/frame, draws/frame`) ;
- le temps de la carte par programme (`the card's time by what ran`) ;
- les appels du jeu dans larp (`the title's frame in the layer`).

Un gain se juge sur la médiane en ville dense (plus de 7000 draws), à scène comparable.
