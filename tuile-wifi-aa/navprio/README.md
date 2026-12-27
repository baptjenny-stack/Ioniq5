# navprio — Priorité navigation NDG « en dur »

Déployé à bord et validé le 27/12 (module actif, choix utilisateur validé à
l'écran, captures `captures/navprio-*.png`).

## Le principe

Comme le module TBT : le helper NDG `ndg_aa_native.so` (extrait du pack NDG
optikas v2026.12.18 — pas dans ce dépôt, voir README racine) est injecté dans
AppProjection par `ndg_inject` **en dur à chaque boot** (unité
`module-aa-navfocus/aa-navfocus.service`), et la priorité navigation
(`AA_NAV_FOCUS` : 0 usine, 1 AA, 2 les deux, 3 voiture) se choisit dans la
tuile WiFi (bandeau PRIORITÉ NAVIGATION, 4 chips). Le pont mémorise le choix
dans `/rw_data/aa/navprio.conf` (survit aux reboots) et le ré-assert dans
`/tmp/.ndg_settings.conf` (tmpfs, réécrit en entier par d'autres scripts —
auto-guérison prouvée).

- `module-aa-navfocus/arm.sh` — autonome : attente pid stable (8 s), attente
  TracerPid=0 (sérialisation ptrace entre injecteurs), stage tmpfs
  copy-then-rename, injection `ndg_inject`, attente FIFO (créée par le
  helper), application du choix (seed owner D-Bus read-only + `navfocus N`),
  boucle de garde 5 s (re-injection si AppProjection change de pid).
- Pont : `daemon/aa_btn/aa_btn_daemon_v5.c` — `GET /navprio`
  (`{ok,set,helper,live}`) + `POST /navprio?value=N` (persiste + applique si
  le helper est chargé ; anti-spam 1 s) + auto-guérison de la clé.
- Tuile : `qml/WifiPage.candidat-navprio.qml` (déployée, validée) — bandeau +
  4 chips + ligne d'état live (« actif · guide : … »).
- Bancs : `test/test_navprio.sh` (24 checks), `module-aa-navfocus/test/test_arm.sh`
  (13 checks — 6 scénarios dont changement de pid).

## Outils tactiles (`outils-tactile/`)

Sagas du 27/12 (tentative de tap virtuel autonome) — documentées pour ne pas
les retenter aveuglément :

- le contrôleur tactile SiW (`/dev/input/event1`, alias `/dev/input/touch`)
  est en **protocole A** (SYN_MT_REPORT + SYN_REPORT, pas de slot) et son
  espace de coordonnées = **les pixels écran** (tap réel sur la tuile WiFi :
  (502, 490)) — `decode_tap.py` décode un dump evdev (24 o/event) ;
- **l'injection y est impossible** : les écritures dans `event1` sont avalées
  par le driver (enregistreur simultané = 0 octet), pas de `/dev/uinput` dans
  ce noyau 4.1.27, pas d'outil inject — `tap2.sh` (protocole A corrigé) ne
  peut donc pas simuler un doigt. Le pilotage à distance des pages passe par
  la tuile elle-même (chantier v6 « pilotage », mis de côté — voir RECAP).
