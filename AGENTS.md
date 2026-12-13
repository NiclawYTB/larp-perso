# Consignes pour les agents (Codex, ChatGPT, Claude, etc.)

Ce dépôt est une version personnelle de **larp**, la couche qui fait tourner la version Xbox Series de
GTA VI sur PC (D3D12). Depuis le 13 décembre 2026, elle est basée sur **iceboerg00/larp-amd 4.5.1**
(tag `v2026.12.06-amd-4.5.1`), avec par-dessus des optimisations **uniquement côté processeur**.
La branche `main` correspond à ce qui tourne réellement sur le PC du propriétaire.

L'ancienne base (larp-amd 4.6.1 avec nos ajouts) est gardée dans la branche `ancien-4.6.1-qualite`.
**Ne pas y revenir** : sur ce PC, la 4.6 et la 4.6.1 font des flashs de lumière (vitres, lampes et reflets
qui « explosent » en blanc, vert ou rose) que la 4.5.1 n'a pas.

Le propriétaire est francophone : **écris les descriptions de PR en français**, simplement, en disant le
gain attendu et le risque.

## Le PC cible

| Pièce | Détail |
|---|---|
| Carte graphique | AMD Radeon RX 6650 XT 8 Go (RDNA 2, shaders en wave64), Resizable BAR actif |
| Processeur | AMD Ryzen 5 5600 (6 cœurs / 12 threads) |
| Mémoire | 32 Go DDR4 3600 |
| Système | Windows 11, écran principal 1920x1080 à 165 Hz |
| Jeu | mode Series S, 30 fps visés, FSR (ultra performance), rendu interne fixé par `LARP_UPSCALER_SCALE` |

Réglages actuels : `perso/config/` (settings.ini du jeu, options.ini de larp, launch.ps1, lanceur).

## Où on en est (mesures dans `perso/mesures/`)

4.5.1 officielle, rendu 1152x656 (`LARP_UPSCALER_SCALE=0.6`), `gpu_debug = off`, `LARP_DSTORAGE_WORKERS=4` :

| Partie | Médiane générale | Ville dense (≥7000 draws) médiane | 10 % les plus lents |
|---|---|---|---|
| 13/12, 22 min | 27 fps | 26,3 fps | 22,6 fps |

Aucune erreur dans le journal. À 1440x816, sans ces réglages : environ 20 fps.

**Diagnostic : la 4.5.1 est limitée par le processeur.** Avec `gpu_debug = on`, la préparation des images
prenait 8 à 10 ms ; sans, environ 4 ms. Le but est de remonter le rendu à **1440x816** sans perdre de fps.

## Ce que `main` ajoute à la 4.5.1

Rien dans `crates/larp-shader/` ni dans `shaders/` : **pas de retraduction, éclairage identique à la 4.5.1**.

- **larp-amd #144** : sortie à la taille de l'écran (1080p) au lieu de 4K réduit par Windows. Environ +6 fps mesurés sur la 4.6.1.
- **larp-amd #726** (c7d9aa16) : une référence de descripteur est retirée avant que son emplacement soit réutilisé (contre des fautes de page de la carte).
- **larpcity** #1419, #1065, #1447 (Touch paresseux), #3028, #4136, #4083, #3726, #3900 (envoi des seules plages modifiées), #3570 (envois regroupés), #3072, #1576 (file des emplacements sans rescan O(N²)).
- Deux optimisations à nous : DispatchMesh sur la liste déjà convertie, copie du memo empruntée au lieu de clonée.
- Les PR ChatGPT #5, #6, #7 et #11 de ce dépôt.
- Le curseur caché quand la souris ne bouge pas (larp-amd #873, partie curseur seulement).

Le détail est dans `git log v2026.12.06-amd-4.5.1..main` et `perso/HISTORIQUE-BUILDS.txt`.

## Règles pour une pull request

1. **Une seule optimisation par PR**, petite et lisible. Pas de reformatage massif.
2. **Ne touche pas `crates/larp-shader/` ni `shaders/`** sauf demande explicite. Ces dossiers forment la clé
   du cache des shaders (retraduction de 10 à 45 minutes) et c'est là que naissent les bugs de lumière.
3. Base-toi sur `main` (4.5.1). Une PR écrite pour la 4.6 ou plus récente doit être **adaptée** : beaucoup de
   fonctions de la 4.6 n'existent pas en 4.5.1 (par exemple `check_at`, `packed_shifts`, `has_shift`).
4. Le code ne compile que sous Windows (MSVC, crate `windows`). Si tu n'as pas pu compiler ni lancer
   `cargo test`, **dis-le clairement** dans la PR. Le propriétaire compile et teste en jeu sur son PC.
5. Ne change pas une valeur par défaut (variables `LARP_*`, options) sans l'écrire dans la description.
6. Ne committe jamais de fichiers du jeu, de `larp.exe`, de cache de shaders ou de journaux complets.
7. Pour porter une PR d'un autre fork, indique son lien et son numéro, et garde son message de commit (`cherry-pick -x`).

## Ce qui a déjà échoué (ne pas reproposer)

| Essai | Résultat |
|---|---|
| Base 4.6 / 4.6.1 (dont la liste `no_live_quads` corrigée) | Flashs de lumière |
| larp-amd #835 (priorité des fils) sur 4.5.1 | Contours multicolores puis plantage de la carte (avec `LARP_CARD_TIMES` en même temps) |
| larpcity #5243 (fenêtres lointaines) | Plantage de la carte (TDR), deux fois |
| larpcity #3863 (listes différées) | Nos fils plus lents que ceux du jeu sur ce processeur |
| Rendu 1600x896 | 4 plantages de la carte en 15 minutes |
| `texture_streaming_quality = high` | 13 fps (dépasse les 8 Go de mémoire vidéo) |
| Génération d'images FSR | Gros scintillement sur RX 6000 |
| `taa = 0` | Environ 7 ms de plus par image |
| upscaler `balanced` | 12,7 fps en ville |
| ByBogdy #157 (limite des boucles) + `native_half_ops` | Plantage à l'entrée dans le monde |

## Sources où chercher des améliorations

- **iceboerg00/larp-amd** : la base AMD (4.5.1 ici ; 4.7.x existe mais change le traducteur et la lumière).
- **larpcity/larp** : l'upstream, avec beaucoup de PR de performance côté processeur.
- **Androtim/MiniXS**, **ByBogdy/victory-bogdy**, **skuza-oss/vodka** (vodka : surtout NVIDIA).

## Mesurer

`logs\play.log` (ou `play.log.err`) contient toutes les 5 s une ligne `fps, ms/frame (… ms preparing …), draws/frame`.
En ville, il y a 7 000 à 14 000 draws par image. Les mesures se comparent sur ces scènes denses.
