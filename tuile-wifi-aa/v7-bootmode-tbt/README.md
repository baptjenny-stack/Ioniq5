# v7 — Mode au démarrage (Client/AP) + TBT always-ready

Déployé à bord le 27/12 (v7 puis v7.1 après tests terrain). Tout part de
l'existant : pont `aa_btn_daemon` v5 (bandeau PRIORITÉ NAVIGATION) et
`aa-boot.sh` historique (marqueur `boot_aa` → AP+AA au boot).

## Choix du mode au démarrage (Client / AP)

- **Tuile WiFi** : dans la carte client, sous PRIORITÉ NAVIGATION (séparé par
  un trait), rangée « AU DÉMARRAGE » — pilules **Client** / **AP**, choix
  affiché en permanence, flash de confirmation 4 s.
- **Effet : prochain boot SEUL** — rien ne bascule sur le moment (le présent
  reste piloté par les boutons existants : Activer l'AP, Déconnecter…).
- **Persistant** : le choix vit dans `/rw_data/aa/bootmode.conf`
  (`BOOTMODE=client|ap`), posé par le pont, relu à chaque boot.
- **Pont v7** (`daemon/aa_btn/aa_btn_daemon_v7.c`, binaire déployé md5
  `331329c9…`) : `GET /bootmode` → `{"ok":true,"mode":…}` ;
  `POST /bootmode?value=client|ap` persiste. Détail piège :
  `/bootmode?value=` fait **16** caractères (pas 15 comme `/navprio?value=`).
- **`boot/aa-boot.sh` v7.1** : lit `BOOTMODE` —
  - absent ou `ap` → comportement historique exact (marqueur `boot_aa` →
    `aa-on.sh --boot`) ;
  - `client` → attend le daemon wifi (90 s), `POST /mode?value=client`,
    **vérification patiente** (sondage 5 s × 12 = 60 s par essai, 3 essais
    max) — le daemon applique les demandes **asynchronement** (constaté en
    terrain : « apply ok » 13 s après le POST, un check unique à 12 s ratait
    3 fois et déclenchait le filet à tort, v7.0) ;
  - daemon mort ou client impossible → **filet** : `ap-up.sh` direct (AP de
    secours 10.10.0.1, clé RESCUE-I5) — la voiture reste toujours joignable.
- Déploiement : choix initial `client` (la voiture rejoint la box au boot,
  l'accès SSH de l'agent reste vivant).

## TBT always-ready

Le récepteur nav TBT (`aa_nav.so`) vit en RAM dans AppProjection : si
AppProjection redémarre, TBT meurt silencieusement. La garde `tbt-ready/ready.sh`
(unité `aa-tbt-ready.service`) surveille toutes les 5 s (après un silence
initial de 180 s pour ne pas courir après le kick de boot) :

- AppProjection vivant + **non armé** (pas de `aa_nav.so` dans maps) + **opt-in
  persistant** présent → `tbt-btn.sh start` (re-arme) ;
- opt-in persistant = `/rw_data/aa/tbt-auto` : créé par `tbt-btn.sh start`
  (patch 2 lignes, `mod/tbt-btn.sh`), **effacé par stop** (arrêt volontaire
  honnête : la garde n'arme jamais contre un arrêt volontaire) — la v7.0
  utilisait l'opt-in tmpfs qui disparaît à chaque boot : la garde n'armait
  jamais après un boot sans AA (bug vu en terrain 27/12) ;
- échec d'armement répété → backoff 60 s ;
- la garde journalise ses **observations** (transitions armé/non-armé,
  absences AppProjection) dans `ready.log` pour le post-mortem.

Résultat : TBT armé à chaque boot (~3-4 min après le boot même sans AA ;
~50 s quand AA démarre au boot), prêt avant la première connexion du
téléphone (le service nav est annoncé une seule fois par connexion AA).

## Bancs (PC/WSL, rien à bord)

| Banc | Scénarios |
|---|---|
| `test/test_pont_v7.sh` | 12 sections (navprio v5 + bootmode vierge/client/ap/400/persistance) |
| `test/test_boot_v7.sh` | 8 scénarios (inertie, historique, client immédiat/lent/3 essés/filet/exec-guard) |
| `test/ready/test_ready_v7.sh` | 5 scénarios (absent, 1 ré-armement, opt-in absent, restart, backoff) |

Les bancs pointent `SRC` vers le dossier source : adapter le chemin
(absolu scratch en l'état) et les définitions `-D` en tête de banc.
Visuel de la box : `visuel/visuel-v7-box-demarrage.png`.

## Rollback

Backups à bord : `aa_btn_daemon.avant-v7-20261227`,
`aa-boot.sh.avant-v7-20261227` (+ `.avant-v71`), `WifiPage.qml.avant-v7-20261227`,
`tbt-btn.sh.avant-v71-20261227` — remettre + `systemctl restart aa-btn
aa-tbt-ready` + `kill -15 $(pidof AppHomeScreen)`. Retirer la garde :
`systemctl disable --now aa-tbt-ready` + rm unité + rm `/rw_data/aa/tbt-auto`.
