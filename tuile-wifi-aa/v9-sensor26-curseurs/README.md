# v9 — Sensor 26 : % mini aux bornes + % visé destination (curseurs dans la tuile)

**État : validé terrain 29/12/2026** — itinéraire Normandie→Marseille : Maps replanifie les arrêts en respectant les cibles réglées dans la tuile.

## La fonction

Le sensor 26 Android Auto (`RAW_EV_TRIP_SETTINGS`, identifié par Open-HMG / AwsomeFox `egmp-aa-ev-hmg-api`) permet de dire à Google Maps :
- **champ cdqu.1** : % minimum d'arrivée aux bornes de recharge (Maps insère assez d'arrêts pour y arriver avec au moins ce %)
- **champ cdqu.2** : % visé à l'arrivée à destination
- **champ cdqu.4** : la courbe de correspondance énergie↔affichage (13 points), qui corrige l'écart E-GMP (l'énergie BMS tombe à 0 vers 2,3 % affiché)

Valeur **0 = "auto"** : Maps garde ses propres réglages. C'est le défaut sûr.

## Le format gagnant (deux pièges, deux corrections)

La trame complète, telle qu'envoyée toutes les 5 s après le modèle (sensor 23) :

```
0x80 0x03                                    <- enveloppe transport (idiome sensor 23, prouvé à bord)
tag(26, wire2) len {                         <- RAW_EV_TRIP_SETTINGS
  1: {                                       <- WRAPPER OBLIGATOIRE { 1: cdpz }
    1: cdqu {
      1: varint  (bornes %)                  <- lu seulement si > 0
      2: varint  (destination %)             <- lu seulement si > 0
      4: repeated cdqt { 3: float raw %, 4: float shown % }   (13 points, croissants)
    }
  }
}
```

- **Bug 1** : sans l'enveloppe `0x80 0x03` (copiée de build_frame du sensor 23), le téléphone souscrit au 26 mais jette les trames en silence.
- **Bug 2** : sans le wrapper `{1: cdpz}`, Maps parse les octets comme `RawEvTripSettings { 1: bytes }` → champs désalignés → silence. Le banc terrain d'egmp-aa-ev (ENERGY-MODEL.md) le prouve : `26 + cdpz` direct = ignoré, `26 + {1: cdpz}` = appliqué.

La courbe elle-même : ligne (raw 0 → shown 2,3 %) → (raw 100 → shown 100), ancre E-GMP.

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| `shim/ev_aa_model_shim.c` | Le shim v3 complet : sensor 23 (modèle énergie) + sensor 26 (SocCurve + cibles) + commandes FIFO (`status`, `arm`, `soc N`, `arrival C D`, `reload`) |
| `shim/ev_aa_model.so` | Le build deployé à bord (glibc 2.17, docker debian:jessie, 1 symbole exporté) |
| `shim/build_ev_aa_model.sh` + `gen_cars.py` + `cars.json` + `isoc23_compat.c` + `carlibc_compat.h` | Le kit de build reproductible |
| `feeder/ev-soc-feed-v21.sh` | Le feeder v2.1 : soc réel (`/rw_data/battery/status.json`) + re-application des cibles persistantes (`arrival.conf`) à chaque (re)arm |
| `banc/banc_soccurve.c` + `banc/decode_soccurve.py` | Le banc d'octets : le builder standalone + le décodeur protobuf qui vérifie la structure (3 cas : 20x60, 0x0, 15x0) |
| `banc/test_feeder_v21.sh` | Le banc feeder (F1-F5) — note : simule le cmd_loop du shim (le `cat` en ré-ouverture, un `cat` simple meurt à l'EOF) |
| `banc/doc-sensor26-extrait.txt` | L'extrait du doc source egmp-aa-ev (la section sensor 26) |
| `qml/WifiPage.candidat-v9.qml` | La page v9 déployée : 2 curseurs faits main (pas de QtQuick.Controls) à droite du bouton AA auto |
| `qml-offscreen/` | Le harnais qmlscene offscreen (stubs + modules) pour valider les hunks QML sans la voiture |

Le pont `aa_btn_daemon_v9.c` (+ binaire + `test_pont_v9.sh`, 25 sections TOUS PASS) = dans [`daemon/aa_btn/`](../daemon/aa_btn/).

## Le circuit d'une valeur de curseur

```
curseur (relâchement) -> POST /arrival?value=CxD (pont 8092)
  -> /rw_data/aa/ev/arrival.conf (persistant, survit aux reboots)
  -> FIFO /tmp/ev_aa_model.cmd ("arrival C D", O_NONBLOCK, jamais bloquant)
  -> le shim l'applique -> la prochaine trame 26 (<= 5 s) embarque les cibles
  -> Maps replanifie
```

À la reconnexion AA, le feeder v2.1 ré-applique la cible persistante au nouveau shim. Points connus : l'instance fraîche du shim démarre à 0/0 et le feeder ne ré-envoie pas s'il n'a pas vu de changement (re-application manuelle possible, gap à ficer dans une v9.1).

## Les tests

- banc octets : **TOUT OK** (3 cas : les deux cibles, 0/0 = absent, une seule cible)
- banc pont v9 : **TOUS PASS** (25 sections, 0 warning) — la régression v7/v8 complète + les sections /arrival (persistance, FIFO, 400 invalides, 0x0 = effacement, anti-spam)
- banc feeder : **TOUS PASS** (F1-F5)
- QML : validateur v8 adapté TOUT OK + qmllint rc0 + harnais offscreen HARNESS OK
- Terrain : 26 arrêts planifiés avec 65/70 (conservatif à l'extrême = conforme), réglage à chaud validé (les cibles changent en vol, acceptées par le shim sans reconnexion)

## Restauration à bord

Voir le snapshot complet (`wifi 29-12-26 19-00.zip`, privé) : LISEZMOI-RESTAURATION.txt avec les md5 et la procédure pas à pas.
