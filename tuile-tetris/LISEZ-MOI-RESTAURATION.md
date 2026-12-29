# Tuile Tetris — Ioniq 5 (head unit Gen5W)

Sauvegarde du 29/12/2026 : tuile Tetris de la voiture (datée 23/12 à bord, v42.7)
+ correctif v42.8 injecté le 29/12/2026.

## Contenu

- `TetrisPanel.qml` v42.8 — overlay plein écran du duel (écran splitté vertical,
  deux TetrisGame, Joueur 2 masqué tant qu'il n'a pas touché sa moitié).
  Correctif du 29/12 : bouton « Quitter » déplacé côté conducteur (x:65, haut
  gauche) — avant il était en haut à droite SOUS le masque d'invitation
  Joueur 2 : en mode 1 joueur il fallait d'abord toucher la moitié Joueur 2
  pour pouvoir quitter. Libellé inchangé (« Quitter »).
- `TetrisGame.qml` — le jeu (gravité, score, game over + Rejouer, commandes
  MultiPointTouchArea duel, clusters latéraux v42.5 conservés).
- `component/TetrisTile.qml` — la tuile de l'écran d'accueil.
- `CABLAGE-TETRIS.txt` — md5 d'origine + lignes de câblage : 3 instances
  TetrisTile dans `QHMI_HomeScreenMain_Advanced.qml` (lignes 315/393/471,
  clic → overlay) et l'overlay TetrisPanel (ligne 778 du même fichier).
  La batterie ne référence plus Tetris depuis v42.6 (commentaire only).
- `MANIFESTE.md5` — empreintes des fichiers de ce paquet.

## Destinations à bord

- `TetrisPanel.qml`, `TetrisGame.qml` → `/app/share/AppHomeScreen/qml_eco3.0/HomeScreen/`
- `TetrisTile.qml` → `/app/share/AppHomeScreen/qml_eco3.0/component/`

## Restauration

1. SSH vers la voiture : `ssh -p 2222 -i <clé> car@<ip-voiture>` (la voiture
   doit être sur le wifi client, même réseau).
2. La racine est en lecture seule : `mount -o remount,rw /` (`/app` est sur
   `/` — remonter `/app` seul échoue).
3. Sauvegarder l'existant : `cp -p TetrisPanel.qml TetrisPanel.qml.avant-restore-<date>.qml`
   (idem pour les autres fichiers si besoin).
4. Poser les fichiers par `ssh ... 'cat > <destination>' < fichier` — PAS de
   scp : il n'y a pas de sftp-server à bord.
5. `sync`, puis `md5sum` et comparaison avec `MANIFESTE.md5`.
6. Relancer l'interface : `kill $(pidof AppHomeScreen)` (le superviseur la
   relance). NE PAS faire `pkill -f AppHomeScreen` : le motif matche le shell
   ssh lui-même, qui se suicide. NE PAS oublier `mount -o remount,ro /` après.
7. Contrôle : capture `weston-screenshooter` (250-400 Ko = écran vivant,
   ~4 Ko = écran noir). Pas de cache QML à bord (pas de /root/.cache) : la
   relance charge bien le fichier du disque.

Retour arrière : les `.avant-*` datés à bord (dont
`TetrisPanel.qml.avant-v428-20261229.qml`, md5 `7c00af6e`, état 23/12).
