# Tuile Tetris — Ioniq 5 (head unit gen5w)

Jeu Tetris plein écran sur l'écran d'accueil : une tuile de l'écran d'accueil
ouvre un overlay plein écran en **duel** — écran splitté vertical, Joueur 1
démarre direct, Joueur 2 est masqué derrière une invitation tant qu'il n'a pas
touché sa moitié (un appui rejoint la partie en cours, sans toucher au Joueur
1). Commandes multipoint : les deux joueurs peuvent toucher simultanément.
Gravité, rotation murale (kicks), appui sur le plateau = rotation, drop dur,
score/lignes, game over + Rejouer.

## Fichiers

| Fichier | Destination à bord | Rôle |
|---|---|---|
| `TetrisPanel.qml` | `qml_eco3.0/HomeScreen/` | Overlay plein écran du duel + bouton « Quitter » |
| `TetrisGame.qml` | `qml_eco3.0/HomeScreen/` | Le jeu (une moitié de duel) |
| `component/TetrisTile.qml` | `qml_eco3.0/component/` | La tuile de l'écran d'accueil |

Câblage : 3 instances `TetrisTile` dans `QHMI_HomeScreenMain_Advanced.qml`
(lignes 315/393/471, clic → overlay) et l'overlay `TetrisPanel` (ligne 778 du
même fichier) — voir `CABLAGE-TETRIS.txt`. La tuile batterie ne référence plus
Tetris depuis v42.6.

## État / historique

- **23/12/2026** : v42.7 (duel splitté multipoint) à bord.
- **29/12/2026 — v42.8** : bouton « Quitter » déplacé côté conducteur
  (`x:1740` → `x:65`, aligné sur le jeu Joueur 1). Il était en haut à droite
  SOUS le masque d'invitation Joueur 2 : en mode 1 joueur, il fallait d'abord
  toucher la moitié Joueur 2 pour pouvoir quitter. Libellé inchangé.
  Vérifié au checkeur QML local (qmlscene offscreen, 3 fichiers OK), injecté
  et validé à bord (captures avant/après vivantes).

## Injection / restauration

Procédure complète dans [`LISEZ-MOI-RESTAURATION.md`](LISEZ-MOI-RESTAURATION.md)
(racine en ro : `mount -o remount,rw /` ; pas de sftp à bord → `ssh cat` ;
`kill $(pidof AppHomeScreen)` — JAMAIS `pkill -f AppHomeScreen` ;
remount ro après ; capture de contrôle). Paquet complet :
`package/tuile-tetris-v428-20261229.zip`. Retour arrière : `.avant-v428-20261229.qml`
à bord (état 23/12, md5 `7c00af6e`).
