# v8 "AA automotive" — la totale (29/12/2026)

Etat final du chantier, PROUVE a bord (Ioniq 5 2022 RWD 72,6 kWh, root scourge).

## Les 4 briques

1. **AA sans fil** — canal AP 36 (carplay_channel=36, persiste), eprouve multi-sessions.
2. **TBT toujours pret** — arme au boot via aa-on.sh/tbt-btn (AVANT la session AA),
   garde `aa-tbt-ready` reactivee (boot sans AA), watchdog **v4** : effacement du
   cluster 7 s apres une deconnexion (`AA_TBT_WD_CLEAR_MS=7000`, boucle 1 s,
   relance auto quand le guidage revient < 5 s).
3. **Shim EV (AA automotive)** — `ev_aa_model.so` injecte a chaud dans
   AppProjection (sensor 23 VehicleEnergyModel) : SOC reel (battery_daemon,
   cluster-valide) + capacite 72,6 kWh + courbe de charge Ioniq 5 LR 2022 envoyes
   a Google Maps. Arme AUTOMATIQUEMENT au boot par la garde `ev-auto-arm.sh`
   (unite `aa-ev-auto`, initial 6 s, cycle 10 s, backoff 30 s, relance du feeder
   mort, opt-out persistant `/rw_data/aa/ev/disabled`).
   Bouton tuile **AA auto ON/OFF** (pont v8 endpoint `/ev`) + pastille verte.
4. **Preconditioning Maps -> BMS** — `AA_PRECOND=1` persiste (tbt-btn v7.2
   `settings_ensure` re-assert a chaque boot) : le relay du follower traduit la
   borne Maps (champ charging-station, ex. 300 kW) en trames constructeur
   0x227/0x558 -> 0x0C7/0x4ED (E-GMP) : le BMS declenche le prechauffage.
   PROUVE 29/12 : precond_raw=16, precond_confirmed=true (battery_daemon),
   sequence audible ; le BMS attend naturellement quand la borne est loin.

## Fichiers

| Fichier | md5 | Role |
|---|---|---|
| daemon/aa_btn/aa_btn_daemon_v8.c (+ binaire 1401c2e7) | | pont v8 : GET/POST /ev |
| ev-auto/ev-auto-arm.sh | e5e19369 | garde EV (re-arm au boot/crash) |
| ev-auto/aa-ev-auto.service | bf2461ec | unite systemd (enabled) |
| ev-auto/test_ev_auto.sh | | banc 6/6 PASS (fake AppProjection + mocks) |
| feeder/ev-soc-feed.sh | ff7c8184 | v2 : pidfile pour la garde |
| qml/WifiPage.candidat-v8.qml | bfb8cfa1 | tuile v8 (base ac5d4149, 6 hunks) |
| qml/valide_candidat_v8.py | | validateur (equilibres/refs/accents) — TOUT OK |
| precond/tbt-btn.sh | 236bb284 | v7.2 : AA_PRECOND persistant |
| precond/tbt-watchdog.sh | b2589455 | v4 : clear 7 s |

## Validation

- qmllint : 0 diagnostic (rc 0)
- Instanciation qmlscene offscreen (WSL, stubs) : page chargee 8 s sans planter
  (preuve anti-ecran-noir) — le ficher reel n'est pas retouche (renommages sur copie)
- Banc pont v8 : 21/21 PASS (dont regression navprio/bootmode v7) — le banc a
  attrape le piege `exec VAR=v cmd` refuse par dash/ash (fix setenv dans l'enfant C)
- Terrain : USB + sans fil + 2 boots de preuve ; deconnexion AA sauvage (WiFi+BT
  coupes) puis reconnexion complete = chaine re-armee seule
- Precond : test a l'arret (P) = BMS a accepte et a prechauffe (audible + confirmed)

## Chronologie de boot (prouvee)

12:38:15 garde EV demarree -> 12:38:22 AppProjection repere -> 12:39:17 ARME ->
12:39:18 feeder lance -> (12:39:07 watchdog TBT v4 relance) -> la session AA
n'arrive qu'APRES : le sensor 23 est annonce a la premiere decouverte (12:42:05).

## Backups a bord (29/12/2026)

`/rw_data/aa/bin/{aa_btn_daemon,WifiPage.qml}.avant-v8-20261229`,
`/rw_data/ndg/tooling/modules/aa-cluster-tbt/{tbt-btn.sh.avant-precond,tbt-watchdog.sh.avant-wd2s}-20261229`.
Snapshot complet utilisateur : `wifi 29-12-26 12-55.zip` (bureau).
