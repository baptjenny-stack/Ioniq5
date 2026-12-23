# Ioniq 5 — tuile + sous-menu « Batterie » (état final V1.2.1)

Tuile et sous-menu Batterie pour l'écran d'accueil Hyundai Ioniq 5
(HMC PRM/gen5, `AppHomeScreen` / `qml_eco3.0`). **État final V1.2** : identique
bit à bit à l'état injecté sur la voiture (md5 vérifiés), avec la tuile
Batterie à la place de la tuile « battery » SCOURGE (retirée et archivée).
**V1.2.1** ajoute les candidats préparés le 20/12 soir (non injectés, voiture
hors ligne) : filtres rejeu v36, hint de glisser v37 — voir « En préparation ».

![Page Batterie — jour, en charge AC](visuel/capture_jour.png)

![Page Batterie — nuit (thème sombre, boxes grisées)](visuel/capture_nuit.png)

## Contenu

| Fichier | Rôle |
|---|---|
| `qml/HomeScreen/QHMI_HomeScreenMain_Advanced.qml` | Lanceur d'accueil : notre tuile Batterie sur les 3 pages, à la place de battery SCOURGE |
| `qml/HomeScreen/main.qml` | main.qml déployé : calque icônes wifi + indicateur « DC xxx kW » dans la barre du haut |
| `qml/HomeScreen/main.qml.test-icone-dc` | Variante de test de l'indicateur DC : affiché en permanence, valeur figée 230 kW |
| `qml/component/BatterieTile.qml` | Tuile de l'écran d'accueil (label « Batterie », valeurs T° + kW) |
| `qml/HomeScreen/BatteriePage.qml` | Sous-menu : graphes T°/puissance, session, coût, preheat, trappe de charge, rejeu des sessions DC, T° extérieure, SOC session (v35) |
| `qml/component/battmon/BattMon.qml` | Collecte temps réel (daemon `127.0.0.1:8088`), estimations, historiques |
| `qml/component/battmon/qmldir` | Déclaration du singleton BattMon |
| `qml/component/battmon/ioniq5_model_small.png` | Image véhicule de la box coût |
| `qml/component/battmon/ioniq5_wire_bg.png` | Fond d'écran filaire de la page (masqué la nuit) |
| `scripts/install.sh` | Test anti-écran-noir puis injection (wifi ou hotspot) |
| `scripts/check_qml.py` | Vérif d'équilibre des délimiteurs du QML modifié (scanner à états) |
| `daemon/src/` | Source du daemon v6 (2026-12-20.6) : `/status`, `/sessions`, `/history`, `/price`, `/env` — CSV sessions 5 champs (SOC, kW, T° batt, T° ext) |
| `demo/` | Session DC fictive de test (celle embarquée sur la voiture) : charge 9 → 85 %, 40 min, coupure contact 10 min, T° ext loguée |
| `visuel/` | Captures jour/nuit, GIF d'animation de charge, visuels icône charge DC (dégradé défilant), mockups + capture rejeu/T° ext |
| `ETAT_FINAL.md` | Journal complet des versions v11 → v35 (tests, injections, md5, backups) |

## Fonctions

- **Tuile d'accueil « Batterie »** : température et puissance en temps réel,
  ouvre le sous-menu.
- **Indicateur charge DC dans la barre du haut** : « DC xxx kW » en dégradé
  orange/rouge défilant (vague diagonale, bouclage sans saut), visible
  uniquement pendant une charge rapide DC (`BattMon.chgDC` + puissance valide
  du daemon 8088). Même calque que les icônes wifi d'état (`main.qml`).

![Icône charge DC (dégradé orange/rouge défilant)](visuel/icone_charge_dc.gif)
- **Température batterie** : graphe 2 h horodaté, couleur thermique,
  remplissage dégradé sous la courbe (style mini-graphe SOC) ; **ETA consigne
  preheat 21 °C** pendant le preheat effectif.
- **Température extérieure (V1.2)** : « T° ext : x °C » dans la tuile
  Température batterie (dégradé thermique), lue dans `appClimateModel.ambienTemp`
  (même source que le cluster), poussée au daemon toutes les 10 s (`POST /env`)
  et **historisée dans les CSV de session** (5e colonne `out_temp_c`) ;
  affichage « -- » si indisponible.
- **Puissance de recharge** : graphe 10 min en silhouette dégradée + ligne de
  crête (AC teal / DC bleu), gestion des trous de collecte.
- **Session** : temps, énergie, puissance moyenne, estimés 80 % / 100 % ;
  en AC, décompte temps réel depuis le début de session + heure de fin
  estimée dans la ligne de statut. **SOC départ → fin** de la session dans
  la box (V1.2, affiché en rejeu).
- **Rejeu des sessions DC** : bouton « Rejouer » + menu déroulant (10
  dernières sessions : date · SOC départ → fin · durée · kW max), courbes
  grisées rejouées sur les 3 graphes, **ponts pointillés « reconstruction »**
  sur les coupures contact (trous > 180 s), box session et coût **figés au
  prix enregistré** (endpoint `/price`, prix écrit dans l'en-tête des CSV),
  chip « Historique », retour au direct automatique dès qu'une vraie charge
  démarre. Sessions = CSV horodatés (1 ligne / 30 s,
  SOC/Puissance/T° batt/T° ext) écrits par le daemon dans
  `/voicememo/battmon/sessions/` (142 Mo dédiés) — l'enregistrement continue
  même contact coupé.

![Rejeu d'une session DC : courbes, pont pointillé, box session et coût figés (mockup v34)](visuel/mockup_rejouer_v34.png)
![État final V1.2 sur la voiture : T° ext : 8 °C, slot SOC, preheat actif avec ETA consigne 21 °C](visuel/capture_v35.png)
- **Coût estimé** : molettes « capsule » prix du kW (dégradé
  #1FB3A0/#1EC1D1/#13B1E1), voiture filaire, badge de charge animé
  (voir `visuel/animation_charge.gif`).
- **Preheat batterie** : bouton + machine d'états complète (arrêté / envoi… /
  demandée / démarrage / préparation / actif / arrêt… / non confirmé /
  service indisponible), pastille et texte colorés jour et nuit.
- **Trappe de charge** : ouverture/fermeture via le daemon.
- **Kill log** : purge des historiques temps réel.
- **Thème jour/nuit** (thème auto de la voiture) : jour = fond filaire
  visible, boxes blanches 80 % ; nuit = fond masqué et boxes / boutons /
  chips en **gris #B4B4B4** (anti-éblouissement conducteur, textes noirs
  lisibles).

![Animation de charge (box coût)](visuel/animation_charge.gif)

## Historique condensé (détail complet dans `ETAT_FINAL.md`)

| Versions | Contenu |
|---|---|
| v11–v13 | Page de base : graphes, session, coût, preheat, trappe (dérivé SCOURGE) |
| v14–v16 | Estimés 80/100 %, heure de fin AC, box coût retravaillée |
| v17–v20 | Titre €/kW, fond filaire pleine page, gestion jour/nuit, textes noirs |
| v21–v22 | Recolorisation « Mémos vocaux », SOC permanent horodaté 2 h, mini-graphe SOC, valeurs live en dégradé |
| v23–v25 | Fond filaire élargi puis niveaux d'éclaircissement ajustés |
| v24 | Molettes prix du kW en tambours « capsule » |
| v26 | Remplissages dégradés sous les courbes T° et puissance |
| v27–v28 | Tuile battery SCOURGE retirée/archivée, notre tuile prend sa place (slot 0 du lanceur) |
| v29 | Fond filaire niveau B (traits −45 %) |
| v30 | Nuit : boxes et boutons gris #B4B4B4 (anti-éblouissement) |
| v31–v31.2 | Rejeu des sessions DC complet : menu 10 sessions, fenêtre défilante 600 s, coût figé au prix enregistré (`/price`), ponts pointillés sur coupures contact, chip sans clic-traverse |
| v33–v34 | Nouveau log fictif réaliste 9 → 85 % (plateau 120 kW, taper, coupure contact 10 min au milieu) + colonne T° ext `out_temp_c` (CSV v4) |
| v35 | **V1.2** : T° extérieure dans la tuile (`appClimateModel.ambienTemp`, `POST /env` 10 s, daemon v6) + SOC départ → fin dans le menu et la box session |
| v36–v37 | **V1.2.1** (préparation, non injecté) : filtres rejeu (T° et kW négatifs exclus, plongées corrigées, ponts pointillés) + hint « → glisser » masqué tant que le pan n'a pas de recul |
| v39 | **Journal de bord** (préparation, non injecté) : sessions de ROUTE loggées par le daemon (`drive_*.csv`, 1 ligne / 10 s : SOC, kW traction signés 0x253, vitesse 0x1AB, T° batt, T° ext 0x226, rapport) ; ouverture rapport+READY tenus 15 s, fermeture P tenu 2 min, manoeuvres < 0,2 km écartées, reprise après contact (30 min) ; `/drivesessions` + `/drivehistory` ; menu Rejouer 2 colonnes (Recharge / Route). Décodes validés SCOURGE doc 35. Daemon compilé (md5 `17b4dd47478c`), page 2751 lignes `EQUILIBRE OK` |

## V1.2.1 déployée (20/12 soir)

- `qml/HomeScreen/BatteriePage.qml` (md5 `1f49ee22`) = v35 + filtres v36
  (T°/kW < 0 exclus du rejeu) + hint v37 conditionnel — **posé à bord le
  20/12 soir, md5 vérifié** (backup `BatteriePage.avant-v37-20261220.qml`,
  a8674a0a). Test offscreen avec les args du live : zéro erreur QML.
- **Pourquoi le swipe « ne fait rien » en temps réel** (constaté le 20/12,
  capture ci-dessous) : le pan est borné à `points collectés − 150` (fenêtre
  live). Collecte 4 s en charge / 30 s à l'arrêt, rétention 2 h : il faut
  **10 min de charge** ou **75 min à l'arrêt** avant que le glisser révèle de
  l'historique. Sous le seuil, rien ne bouge — comportement normal, le hint
  v37 cesse de l'annoncer.
- **Daemon v8 déployé** (md5 `476fb23d`, backup `battery_daemon.avant-v8-20261220`)
  : compensation SOC des trous de coupure (`gap_est_kwh`, `energy_total_kwh`
  dans /sessions et /history, clamp 240 kW, fuseau CET) + règle v7 (kw<5 et
  SOC +1.0 %/30 s → kw=-1). Tests v8 12/12 et régression v7 OK.
- Session réelle 090852 (CSV patché, backup `.avant-patch-v8`) : **5,15 kWh
  loggés + 7,52 compensés = 12,67 kWh** vs borne 14,4 kWh / 4,93 € (−12 %).

![Temps réel 20/12 10:31 — hint « glisser » sans historique suffisant (v37 masque ce hint sous le seuil)](visuel/capture_temps_reel_1031.jpg)

## Prérequis

- Le daemon batterie SCOURGE doit être installé et actif sur la voiture
  (`/rw_data/battery/battery_daemon`, HTTP `127.0.0.1:8088`).
- Un ordinateur sous Linux/macOS/Windows (Git Bash) avec `ssh`, sur le réseau
  de la voiture (box maison, port 2222) ou sur le hotspot de la voiture.
- L'état final suppose la tuile battery SCOURGE retirée (faite par
  `install.sh`, avec archivage réversible dans `/rw_data/wifi/backup/`).

## Installation (wifi — méthode habituelle)

```bash
cd ioniq5-tuile-batterie
./scripts/install.sh
```

Le script :
1. teste la voiture sur `car@192.168.1.228:2222` puis le hotspot `car@10.10.0.1:2222` ;
2. construit une zone de test `/tmp/tuile_test` et lance `qmlscene` offscreen
   sur la page et la tuile — **verrou anti-écran-noir** : la moindre erreur
   propre annule l'injection ;
3. demande `GO` ;
4. sauvegarde les fichiers en place (`/rw_data/wifi/backup/*.avant-install`),
   archive puis retire la tuile battery SCOURGE (`*.supprime-install`),
   pousse les nouveaux (page, lanceur, tuile, battmon), vérifie les md5,
   remonte la partition en read-only ;
5. relance l'UI par `kill -15` sur le PID (jamais `killall`) ;
6. nettoye `/tmp`.

## Installation (clé USB)

Le paquet `package/tuile-batterie-v1.tar.gz` est fait pour être copié sur une
clé USB. La voiture n'a pas d'auto-exécution USB : l'injection passe toujours
par SSH depuis un ordinateur. Le rôle de la clé est de transporter le paquet
(ordinateur sans internet, partage à un autre propriétaire…) :

```bash
# depuis la clé montée, par exemple /media/usb
tar xzf /media/usb/tuile-batterie-v1.tar.gz -C /tmp
cd /tmp/tuile-batterie-v1 && ./scripts/install.sh
```

## md5 (état final V1, vérifiés sur la voiture)

```
5ace8229e0825a3b28bd6de06e352360  qml/HomeScreen/QHMI_HomeScreenMain_Advanced.qml
e86f9fb45272e093d99fcd9ac915bd90  qml/HomeScreen/BatteriePage.qml
8d264b8089bd0b37b2dbf32ade7bb6d9  qml/component/BatterieTile.qml
6ad27bd7308c04cf434a5c4a5a681593  qml/component/battmon/BattMon.qml
afcc645a237caf5734e532c5d78df587  qml/component/battmon/qmldir
0cb1cc231db4060e38655860276e299b  qml/component/battmon/ioniq5_model_small.png
e6f8ee518d41bf28edf7682b38a1da22  qml/component/battmon/ioniq5_wire_bg.png
```

## Origine et licences

Projet dérivé de [SCOURGE](https://github.com/nickles-lee/hkg_SCOURGE)
(bouton preheat, trappe de charge, machine d'états, daemon, gabarits de
page/tuile) : ces parties restent sous **AGPL-3.0-only**, comme l'exige la
licence du projet d'origine. Le reste (courbes, session, coût, décomptes AC,
gris nocturne) est un travail original. Usage personnel, sans garantie :
modification non officielle du logiciel de bord, à vos risques et périls.
