# Ioniq 5 — tuile + sous-menu « Batterie » (état v51.1 — accueil 3D)

Tuile et sous-menu Batterie pour l'écran d'accueil Hyundai Ioniq 5
(HMC PRM/gen5, `AppHomeScreen` / `qml_eco3.0`). **État v51.1** : identique à
l'état injecté sur la voiture le 30/12/2026 (v50 : md5 vérifiés à bord ;
v51.1 : validé terrain, capture du jour 10:05). Depuis v48 : nuit sombre
anti-éblouissement + fix priceRestored (v49), **voiture 3D pivotante** sur la
page — 36 trames rot3d issues du modèle evDash, Image+Repeater+Timer 110 ms,
ni Canvas ni texture géante (v50) — et **accueil 3D** : chips
Batterie/Autonomie sous la voiture, pastille éclair + ficelle branchée sur le
flanc, tap = ouverture/fermeture trappe via `POST /chargedoor/open|close`
(v51.1). La tuile Batterie remplace la tuile « battery »
SCOURGE (retirée et archivée).

![Accueil 3D — chips sous la voiture + pastille/ficelle trappe de charge](captures-accueil/capture-port-jour-live.png)

![Page Batterie — rejeu de la session route du 25/12, graphe puissance v47, zoom 50 km](visuel/capture_v47_rejeu_route.png)

![Page Batterie — jour, en charge AC](visuel/capture_jour.png)

![Page Batterie — nuit (thème sombre, boxes grisées)](visuel/capture_nuit.png)

## Contenu

| Fichier | Rôle |
|---|---|
| `qml/HomeScreen/QHMI_HomeScreenMain_Advanced.qml` | Lanceur d'accueil : notre tuile Batterie sur les 3 pages, à la place de battery SCOURGE |
| `qml/HomeScreen/main.qml` | main.qml déployé : calque icônes wifi + indicateur « DC xxx kW » dans la barre du haut |
| `qml/HomeScreen/main.qml.test-icone-dc` | Variante de test de l'indicateur DC : affiché en permanence, valeur figée 230 kW |
| `qml/component/BatterieTile.qml` | Tuile de l'écran d'accueil (label « Batterie », valeurs T° + kW) |
| `qml/HomeScreen/BatteriePage.qml` | Sous-menu : graphes T°/puissance, session, coût, preheat, trappe de charge, rejeu des sessions (DC et route), T° extérieure, SOC session, projection de coût, prix persistant, bouton inactif sur preheat véhicule, ETA estimée (v48), nuit sombre (v49), voiture 3D pivotante tactile (v50/v51) |
| `qml/component/QBatteryHomeItemEco3.qml` | **Accueil 3D** : fond usine masqué, voiture rot3d-accueil (4 variantes jour/nuit × normal/red), % sur le vitrage, chip Autonomie (v51.1) |
| `qml/component/QButtonBatteryHomeItemEco3.qml` | **Accueil 3D** : chips Batterie/Autonomie sous la voiture + pastille éclair/ficelle trappe de charge — tap = `POST /chargedoor/open\|close` daemon 8088, état `/status` rafraîchi 5 s (v51.1) |
| `qml/component/battmon/BattMon.qml` | Collecte temps réel (daemon `127.0.0.1:8088`), estimations, historiques, échantillonnage traction 4 h (v47) |
| `qml/component/battmon/qmldir` | Déclaration du singleton BattMon |
| `qml/component/battmon/ioniq5_model_small.png` | Image véhicule de la box coût |
| `qml/component/battmon/ioniq5_wire_bg.png` | Fond d'écran filaire de la page (masqué la nuit) |
| `qml/component/battmon/rot3d/` | 36 trames 260×154 de la voiture 3D pivotante de la page (v50, modèle evDash, cycle Timer 110 ms) |
| `qml/component/rot3d-accueil/` | 4 rendus de la voiture 3D de l'accueil (jour/nuit × normal/red, v51.1) |
| `scripts/install.sh` | Test anti-écran-noir puis injection (wifi ou hotspot) |
| `scripts/check_qml.py` | Vérif d'équilibre des délimiteurs du QML modifié (scanner à états) |
| `rot3d-generateur-accueil.py`, `rot3d-generateur-frames2.py` | Générateurs des rendus 3D (maillage → PNG : décimation clustering, z-buffer, lambert, supersampling ×2) |
| `daemon/src/` | Source du daemon v6 (2026-12-20.6) : `/status`, `/sessions`, `/history`, `/price`, `/env` — CSV sessions 5 champs (SOC, kW, T° batt, T° ext) |
| `demo/` | Session DC fictive de test (celle embarquée sur la voiture) : charge 9 → 85 %, 40 min, coupure contact 10 min, T° ext loguée |
| `package/` | Paquets prêts à copier : `tuile-batterie-v1.tar.gz` (historique) + `tuile-batterie-complete-v51.1-20261230.zip` — **paquet complet de restauration, référence** (état v51.1, manifeste md5 84 fichiers, guide pas à pas) + `tuile-batterie-complete-v48-20261229.zip` (état v48 + bazar historique v8 → v46) |
| `visuel/` | Captures jour/nuit, capture v47 (rejeu route), schéma de fonctionnement, mockups validés, GIF d'animation de charge |
| `captures-accueil/` | Capture live de l'accueil 3D (trappe ouverte, jour, 30/12) |
| `ETAT_FINAL.md` | Journal complet des versions v11 → v35 (tests, injections, md5, backups) |
| `NOTES-CORRECTIONS.md` | Journal des corrections et injections v36 → v47.8 (29/12) |

## Fonctions

- **Tuile d'accueil « Batterie »** : température et puissance en temps réel,
  ouvre le sous-menu.
- **Indicateur charge DC dans la barre du haut** : « DC xxx kW » en dégradé
  orange/rouge défilant (vague diagonale, bouclage sans saut), visible
  uniquement pendant une charge rapide DC (`BattMon.chgDC` + puissance valide
  du daemon 8088). Même calque que les icônes wifi d'état (`main.qml`).
- **Température batterie** : graphe 2 h horodaté, couleur thermique,
  remplissage dégradé sous la courbe qui **suit la couleur de la donnée**
  (v47.6) ; **ETA consigne preheat 21 °C** pendant le preheat effectif,
  puissance de chauffe (`heaterKw`) affichée.
- **Température extérieure (V1.2)** : « T° ext : x °C » dans la tuile
  Température batterie (dégradé thermique), lue dans `appClimateModel.ambienTemp`
  (même source que le cluster), poussée au daemon toutes les 10 s (`POST /env`)
  et **historisée dans les CSV de session** (5e colonne `out_temp_c`) ;
  affichage « -- » si indisponible.
- **Puissance instantanée (v47)** : graphe style « consommation » —
  remplissage dégradé deux tons coupé à l'axe zéro (ambre = traction,
  vert = régénération), abscisse en **km de session**, zoom **20 / 50 / 100 km**,
  ligne moyenne pointillée signée, échelle Y sur le **P98** (pics brefs rognés
  et marqués « ▲ pic N kW hors cadre », un pic soutenu étire toujours l'axe).
  Échantillonnage dans BattMon (singleton vivant depuis le boot, fenêtre
  glissante 4 h / 8 000 pts) : le tracé existe **dès qu'une session de route
  démarre**, sans avoir à ouvrir la tuile.
- **Session** : temps, énergie, puissance moyenne, estimés 80 % / 100 % ;
  en AC, décompte temps réel depuis le début de session + heure de fin
  estimée dans la ligne de statut. **SOC départ → fin** de la session dans
  la box (affiché en rejeu).
- **Rejeu des sessions (DC et route)** : bouton « Rejouer » + menu déroulant
  2 colonnes (Recharge / Route — 10 sessions chacune : date · km ou SOC ·
  durée), courbes rejouées sur les 3 graphes, **ponts pointillés
  « reconstruction »** sur les coupures contact (trous > 180 s), box session
  et coût **figés au prix enregistré** (endpoint `/price`, prix écrit dans
  l'en-tête des CSV), chip « fin », retour au direct automatique dès qu'une
  vraie charge démarre. Rejeu **décimé ~1 200 points** (v47.7) : fluide au
  balayage, pics conservés. Sessions = CSV horodatés écrits par le daemon
  dans `/voicememo/battmon/sessions/` (142 Mo dédiés) — l'enregistrement
  continue même contact coupé.
- **Coût de la recharge (v48)** : molettes « capsule » prix du kW (dégradé
  #1FB3A0/#1EC1D1/#13B1E1), voiture filaire, badge de charge animé.
  **Hors charge** : le coût estimé devient une **projection du prochain
  branchement** (kWh manquants jusqu'à 80 % — ou 100 % si SOC ≥ 80 — × prix
  tourné), recalculée en continu. **En charge** : coût de la session,
  recalculé si on retouche le prix (correction d'oubli). **Prix persistant** :
  au démarrage la tuile lit le dernier prix archivé du daemon (`GET /price`)
  — fini le retour à 0,59 €, et le push de démarrage qui écrasait l'archive
  est supprimé.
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

## Nouveautés V1.3 — refonte v47 + coût v48 (29/12/2026)

### Graphe puissance relu pour la lecture

![Graphe puissance — zoom 50 km, moyenne, échelle P98 (mockup validé)](visuel/mockup_puissance_v47.png)

- remplissage dégradé deux tons coupé à l'axe zéro (choix A validé : ambre
  0.75→0.08 en traction, vert 0.08→0.75 en régénération) ;
- abscisse en **km de session** (axe linéaire, graduations 20/15/10/5/0),
  boutons de zoom **20 / 50 / 100 km** dans le titre ;
- ligne moyenne **signée** sur les échantillons visibles ;
- échelle Y sur le **P98** des |kW| visibles : un pic bref ne déforme plus
  tout le graphe — il est rogné au cadre et signalé « ▲ pic N kW hors
  cadre », un pic soutenu étire toujours l'axe ;
- crête décimée (et non supprimée) quand la densité monte : visible au
  balayage ;
- échantillonnage **déplacé dans BattMon** : vivant depuis le boot, le tracé
  existe dès le début d'une session de route (fini le traçage conditionné à
  l'ouverture de la tuile) ;
- portage complet au rejeu des sessions route : km reconstruits depuis la
  vitesse, mêmes couleurs, mêmes zooms, trous > 180 s en pont pointillé.

### Carte température : le rejeu au rendu live

- chaque segment du rejeu prend la **couleur thermique de la donnée**
  (`tempColor` : bleu foncé −10 °C → bleu clair 20 °C → vert 21 °C →
  jaune ~30 °C → rouge 40 °C) — fini le trait ambre uni ;
- le **remplissage sous la courbe suit aussi la couleur** de la donnée
  (tranches verticales décimées, alpha 0.16) — live et rejeu ;
- rejeu décimé (~1 segment / 2 px, ~1 200 points sur la session test de
  4 058) : fluide au balayage, le pic de 160 kW est conservé.

### Box coût : projection live et prix persistant

![Box coût — projection live du prochain branchement (mockup v48)](visuel/mockup_cout_projection_v48.png)

- **hors charge**, le gros chiffre affiche le coût **projeté du prochain
  branchement** : kWh manquants jusqu'à 80 % (ou 100 % si SOC déjà ≥ 80)
  × prix tourné — recalculé en continu, on peut comparer les tarifs avant
  d'arriver à la borne ;
- **en charge**, coût de la session en cours ; la molette reste réglable
  (correction d'oubli), le total se recalcule ;
- **le prix survit aux redémarrages** : au démarrage la tuile lit
  `GET /price` (le daemon archive chaque changement dans `price.txt`) —
  0,59 € ne reste que le tout premier lancement ; le push de démarrage qui
  écrasait l'archive avec la valeur par défaut a été supprimé ;
- chip « ● Direct / ● fin » remonté en haut de la mini-box SOC (fin du
  chevauchement avec la valeur en balayage).

### Schéma de fonctionnement

![Schéma de fonctionnement détaillé : sources, daemon, colonne direct et colonne logué](visuel/schema_fonctionnement.png)

## Historique condensé (détail complet dans `ETAT_FINAL.md` et `NOTES-CORRECTIONS.md`)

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
| v36–v37 | **V1.2.1** : filtres rejeu (T° et kW négatifs exclus, plongées corrigées, ponts pointillés) + hint « → glisser » masqué tant que le pan n'a pas de recul |
| v39 | **Journal de bord** : sessions de ROUTE loggées par le daemon (`drive_*.csv`, 1 ligne / 10 s) ; `/drivesessions` + `/drivehistory` ; menu Rejouer 2 colonnes (Recharge / Route) |
| v40–v42 | Session route manuelle (bouton de la barre de titre, 1 appui = arrêt), session courte affichée entière, kW du preheat (`heaterKw`), croix de suppression des sessions, TBT always-ready |
| v46 | Daemon v46 : horloge monotone du daemon, garde anti-pic (`kwRaw` → `kwShown`), compensation SOC des coupures contact, ancre de repli AC |
| v47 | Refonte mise en page : graphe T° aligné sur la colonne gauche (`sideTileH`), graphe puissance regagne 332 px, largeurs inchangées |
| v47.1–v47.3 | Graphe puissance style « consommation » : dégradé deux tons, abscisse km, zoom 20/50/100 km, moyenne signée, échantillonnage dans BattMon 4 h / 8 000 pts, crête décimée au balayage |
| v47.4–v47.6 | T° rejeu = rendu live exact (couleur thermique par segment), remplissage qui suit la couleur de la donnée (live et rejeu) |
| v47.7 | Rejeu fluide : décimation ~1 200 pts (pics conservés), tracé T° allégé, plus de repaints à vide en rejeu |
| v47.8 | **V1.3** : coût = projection live hors charge, prix restauré du daemon au démarrage (fini l'init 0,59), chip Direct remonté, points discrets du tracé T° rejeu supprimés |
| v48 | **V1.3.1** : bouton inactif pendant un preheat lancé par le véhicule (réactivation ≤ 5 s après relâchement du BMS, ou quand la T° redescend sous 21 °C si la consigne est atteinte), ETA « estimée » pendant les 3-5 premières minutes (mini-table du modèle appris — le capteur 0x2FC rapporte des degrés entiers — la mesure reprend la main ensuite) |
| v49 | Nuit sombre anti-éblouissement + fix `priceRestored` |
| v50 | **Voiture 3D pivotante** sur la page : 36 trames rot3d 260×154 (modèle Ioniq 5 extrait de l'APK evDash, CC-BY 4.0 dannzjs/Sketchfab, décimation clustering 8657 sommets / 19 123 triangles), rendu z-buffer + lambert + supersampling ×2, cycle Timer QML 110 ms — Image+Repeater+Timer uniquement, ni Canvas ni texture géante (limite SoC) |
| v51–v51.1 | **Accueil 3D** : chips Batterie/Autonomie calées sous la voiture, pastille éclair + ficelle bezier branchée sur le flanc (tap = `POST /chargedoor/open\|close`, état `/status` 5 s, éclair vert + liseré vert port ouvert, pastille grise daemon off), tactile rot3d (signe corrigé après retour utilisateur) |

## V1.2.1 déployée (20/12 soir)

- `qml/HomeScreen/BatteriePage.qml` (md5 `1f49ee22`) = v35 + filtres v36
  (T°/kW < 0 exclus du rejeu) + hint v37 conditionnel — **posé à bord le
  20/12 soir, md5 vérifié** (backup `BatteriePage.avant-v37-20261220.qml`,
  a8674a0a). Test offscreen avec les args du live : zéro erreur QML.
- **Pourquoi le swipe « ne fait rien » en temps réel** (constaté le 20/12) :
  le pan est borné à `points collectés − 150` (fenêtre live). Collecte 4 s en
  charge / 30 s à l'arrêt, rétention 2 h : il faut **10 min de charge** ou
  **75 min à l'arrêt** avant que le glisser révèle de l'historique. Sous le
  seuil, rien ne bouge — comportement normal, le hint v37 cesse de
  l'annoncer. *(v47 : la fenêtre passe à 4 h / 8 000 pts dans BattMon.)*
- **Daemon v8 déployé** (md5 `476fb23d`) : compensation SOC des trous de
  coupure (`gap_est_kwh`, `energy_total_kwh` dans /sessions et /history,
  clamp 240 kW, fuseau CET) + règle v7 (kw<5 et SOC +1.0 %/30 s → kw=-1).
- Session réelle 090852 (CSV patché) : **5,15 kWh loggés + 7,52 compensés =
  12,67 kWh** vs borne 14,4 kWh / 4,93 € (−12 %).

![Temps réel 20/12 10:31 — hint « glisser » sans historique suffisant](visuel/capture_temps_reel_1031.jpg)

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
6. nettoie `/tmp`.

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

## md5 (état v51.1 — paquet de restauration du 30/12/2026)

Octets exacts poussés/injectés le 30/12 (QML v51.1 depuis le dépôt,
infrastructure et données depuis l'état embarqué du 30/12) — **revérifiés à
bord le 30/12 soir : 76/84 OK**, écarts = fichiers vivants du daemon
(`daemon.log`, `status.json`, `model_meta.json`, `price.txt`, `drive.state`),
2 sessions CSV déplacées en `voicememo/battmon/backup/` (déplacées, pas
perdues) et `QBatteryHomeItemEco3.qml` poussé en LF (corrigé dans le paquet).
Liste complète aux chemins voiture dans
`package/tuile-batterie-complete-v51.1-20261230.zip`
(`MANIFESTE.md5`, 84 fichiers — rot3d/ et rot3d-accueil/ inclus) :

```
90485d683bd72337d7119ca5b8edb0d0  qml/HomeScreen/BatteriePage.qml              (v51.1)
a6e055d83e19e67e322446d0138fdec6  qml/component/QBatteryHomeItemEco3.qml       (v51.1, poussé LF — md5 vérifié à bord)
18e703899933cb276766ba741c4a4574  qml/component/QButtonBatteryHomeItemEco3.qml (v51.1)
c4bbba23ff3a0740ea00a0e487067207  qml/component/BatterieTile.qml
05296e783d7b1a138ecec26e46e204c1  qml/component/battmon/BattMon.qml
6fde7a0d9b94abf461a594a68246923e  qml/component/battmon/qmldir
0cb1cc231db4060e38655860276e299b  qml/component/battmon/ioniq5_model_small.png
e6f8ee518d41bf28edf7682b38a1da22  qml/component/battmon/ioniq5_wire_bg.png
604d9c7af8f56982946e9ab00aca866f  qml/HomeScreen/QHMI_HomeScreenMain_Advanced.qml (copie voiture 30/12)
e75e79a1b8058cb722a35656e7d21d2b  qml/HomeScreen/main.qml (icônes v3, calque icone-dc-ui)
```

## Origine et licences

Projet dérivé de [SCOURGE](https://github.com/nickles-lee/hkg_SCOURGE)
(bouton preheat, trappe de charge, machine d'états, daemon, gabarits de
page/tuile) : ces parties restent sous **AGPL-3.0-only**, comme l'exige la
licence du projet d'origine. Le reste (courbes, session, coût, décomptes AC,
gris nocturne) est un travail original. Usage personnel, sans garantie :
modification non officielle du logiciel de bord, à vos risques et périls.
