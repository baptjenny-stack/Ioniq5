# NOTES-CORRECTIONS — tuile batterie (travail hors voiture, avant GO injection)

Chaque correction : ce qui a été changé, preuve, md5 avant/après. Rien n'est injecté sans GO.

## 1. CORRIGÉ (local) — anomalie « consigne ≈ 30 h 30 » du preheat

**Fichier** : `app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml` (fonction `preheatEtaText()`, ligne 786)

**Cause** : le repli local de l'ETA calcule `(21 − T°min) / pente × 3600` et le passe à
`fmtEta()`, qui attend des **secondes**. Or la pente (`etaSlopeCPerMin()`) est en **°C/min**,
donc `(écart °C) / (pente °C/min)` donne des **minutes** → il fallait `× 60`. Le `× 3600`
(v15) affichait **60× trop**.

**Preuve par reconstruction** :
- le texte observé « consigne **≈** 30 h 30 » ne peut venir que de cette branche : le « ≈ »
  n'existe que dans le repli local ; la branche daemon (`eta_21c_s`) écrit « consigne 21 °C
  dans … » sans « ≈ » ;
- 30 h 30 = 109 800 s = 1 830 min. Repli corrigé : 1 830 min → `fmtEta(109 800)` ;
  ETA réelle = 30 min 30 s → écart 10,5 °C ÷ pente 0,34 °C/min — un rythme de préchauffe
  parfaitement normal. L'énormité venait du facteur, pas de la mesure.
- le daemon renvoyait bien `eta_21c_s = −1` (`eta_source: "none"` dans le /status du 29/12) :
  son modèle n'avait pas encore de données et son repli « 2c » exige un préconditionnement
  signalé par le BMS — d'où le passage par le repli local de la page.

**Changement** : `× 3600` → `× 60` + commentaire v47 (4 lignes).

**md5** : avant `7ba0ce6d` (voiture) → après `5a4f32af`. Sauvegarde :
`BatteriePage.avant-fix-eta60-20261229.qml` (md5 `7ba0ce6d`).
**Test** : `check-qml-local.sh` → les 4 fichiers OK sous `qmlscene`.

## 1bis. CORRIGÉ (local) — rafraîchissement lent de l'ETA (constat propriétaire)

**Constat** : « le rafraîchissement de cette donnée est un peu long ». Précision importante :
l'ETA est un **affichage**, elle n'ordonne rien (voir 1ter).

**Cause** : la page interroge `/status` et `/model` toutes les **2 s** (`phPoll`, v42.4) — la
T° min arrive donc vite. Mais la pente du repli local lisait `tempHist` de **BattMon**, qui
n'est alimenté que toutes les **30 s à l'arrêt** (le preheat n'est pas une charge : le Timer
BattMon est sur sa branche 30 s). Résultat : la pente, donc l'ETA affichée, ne bougeait que
par bonds de 30 s, alors que le texte est recalculé chaque seconde sur des données stalées.

**Changement** (v47) : la page tient son propre historique T° rapide —
- `phTempHist` / `phTempHistT` alimentés dans `phApplyStatus()` à chaque `/status` (garde
  anti-doublon 1,9 s, même règle que `pushDrvKw`), fenêtre glissante 10 min ;
- `etaSlopeCPerMin()` lit désormais `phTempHist` (mêmes gardes : ≥ 3 points, fenêtre ≥ 2 min).
L'ETA se met donc à jour au rythme du poll (2 s), et la pente reste moyenne sur 10 min
(stabilité) avec des points frais toutes les 2 s (réactivité).

**md5** : `5a4f32af` (après fix ×60) → `4fcbcbf8`. Sauvegarde :
`BatteriePage.avant-fix-eta-refresh-20261229.qml` (md5 `5a4f32af`).
**Test** : `check-qml-local.sh` → 4 fichiers OK.

## 1ter. INTÉGRÉ (local, v47) — l'ETA suit aussi un preheat lancé par le véhicule seul

**Demande** : « le point 1 peut-il être intégré dans v47 ? » — oui, et **sans toucher au C**
(donc sans être bloqué par la source v46 absente) : le `/status` du daemon expose déjà
`precond_raw`, `precond_confirmed` et `precond_age_ms` — l'état du BMS, quel que soit
l'émetteur (notre burst micom ou le véhicule lui-même).

**Changement** (v47) :
- `phPrecondConfirmed` alimenté dans `phApplyStatus()` depuis `d.precond_confirmed`, avec
  garde de fraîcheur : trame plus vieille que 5 s (`precond_age_ms > 5000`) = ignorée —
  un CAN muet ne doit pas coller l'ETA ;
- `preheatEtaActive` = daemon répondant ET (`preparing` OU `active` OU `phPrecondConfirmed`)
  → l'ETA et l'éclair ⚡ apparaissent aussi sur un preheat du véhicule (programmation usine,
  app Hyundai) ;
- **le bouton Start/Stop reste piloté par `phHeaterState`** (choix affiché) : on *affiche*,
  on ne *commande* pas — le bouton ne prétendra pas arrêter un preheat de l'usine.

**Vérifié** : les trois champs existent dans le `/status` réel du 29/12 (`precond_raw:0`,
`precond_confirmed:false`, `precond_age_ms:991`) ; `check-qml-local.sh` → 4 fichiers OK.

**md5** : `4fcbcbf8` (après fix rafraîchissement) → `085bc7c4`. Sauvegarde :
`BatteriePage.avant-fix-eta-precond-20261229.qml` (md5 `4fcbcbf8`).

**Réserve d'affichage** : l'ETA reste calculée vers **21 °C** — pour un preheat usine qui
vise plus haut (~20-25 °C avant charge rapide), l'heure affichée est une approximation ;
le point d'arrivée exact n'est pas exposé par le BMS.

## 2. À VALIDER SUR ROUTE — précisé après retour propriétaire

**La valeur ⚡ kW n'est PAS la puissance de recharge DC/AC** : c'est la puissance **envoyée
pendant la chauffe (preheat)** jusqu'à la consigne BMS (21 °C). Elle existe déjà ailleurs sur
la voiture (le cluster l'affiche) — la page en est un miroir (v41 : éclair « puissance
preheat » du mockup cluster ; v42.2 : `pwrInstantHeat` avec repli PTC).

**Conséquence — point « tuile du menu 0 kW pendant le preheat » : classé sans suite.** La
tuile affiche la puissance de **recharge** (« 0 kW » est donc correct pendant un preheat) ;
la page affiche la puissance de **chauffe**. Ce ne sont pas deux vues d'une même valeur,
et aucune retouche n'est faite.

**Reste à valider à l'écran (on testera)** : est-ce que ce miroir lit la bonne valeur —
photo du 23/12 : 0,0 kW affiché pendant que l'usine voyait 4,5 → 3,9 kW (c'est ce qui avait
motivé v42.2). Au prochain preheat réel : comparer ⚡ affiché ↔ cluster.

## 3. INTÉGRÉ (local, v47) — garde-fou ETA (proposition acceptée)

Deux règles dans `preheatEtaText()`, appliquées aux DEUX branches (daemon `/model` et pente
locale) :

1. **Rien ne chauffe = pas de temps affiché** : si `BattMon.heaterKw` est connu (≥ 0) et
   `< 0,5 kW` → l'ETA ne s'affiche pas. Une pente plate (pack qui ne chauffe pas, ou heater
   engagé sans puissance) ne donnera plus de temps absurde. Cas `heaterKw = −1` (modèle usine
   absent, qmlscene seul) : on affiche quand même — inconnu ≠ zéro.
2. **Plafond d'affichage 1 h 30** : au-delà de 5 400 s (les deux branches), le texte devient
   « consigne 21 °C dans **> 1 h 30** » au lieu d'un chiffre sans valeur prédictive.

**md5** : `085bc7c4` (après ETA véhicule) → `792e3b96`. Sauvegarde :
`BatteriePage.avant-fix-eta-garde-20261229.qml` (md5 `085bc7c4`).
**Test** : `check-qml-local.sh` → 4 fichiers OK.

## 3bis. INTÉGRÉ (local, v47) — statut visible sur un preheat du véhicule seul (constat réel)

**Constat propriétaire (essai réel)** : le BMS a préchauffé la batterie seul (normal), mais le
statut sous le bouton restait sur « arrêté » (gris) — aucune mention « actif / démarré ».

**Cause** : la pastille + le texte (`phStatusText/Dot/Ink`, v13/v22) ne lisent que la machine
d'états du daemon (`phHeaterState`), qui reste `idle` quand le véhicule chauffe de lui-même
(le daemon ne suit le BMS hors de nos demandes que dans le cas « timeout-origin »).

**Changement** (v47) :
- `phPrecondRaw` (valeur brute du BMS : 5 = preparing, 16/21 = active) lu dans `/status` ;
- les trois fonctions de statut gagnent une branche placée **après** les états du daemon :
  - `phPrecondRaw === 5` → « **préparation (véhicule)** » (jaune `#E3C93E` / encre `#8F7A18`),
  - sinon → « **actif (véhicule)** » (vert `#34C47C` / encre `#1E7A52`).
Quand c'est NOUS, `preparing`/`active` parlent avant — pas de faux « (véhicule) » sur notre
propre burst. Le bouton Start/Stop n'est pas touché : on affiche, on ne commande pas.

**md5** : `792e3b96` (après garde-fou) → `e07d477d`. Sauvegarde :
`BatteriePage.avant-fix-statut-vehicule-20261229.qml` (md5 `792e3b96`).
**Test** : `check-qml-local.sh` → 4 fichiers OK.

## 4. INTÉGRÉ (local, v48) — ETA estimée dès le début d'un preheat (constat AA/Maps du 29/12)

Constat (photo propriétaire) : preheat lancé par Google Maps / AA sans fil —
chip « ● actif (véhicule) » correct, éclair « 4.9 kW » affiché, mais **pas
d'ETA**. Diagnostic : les deux sources d'ETA sont mesurées — le `/model` du
daemon renvoie `eta_21c_s = -1` tant que SA pente n'est pas mesurable
(`warm_rate = 0`), et le repli pente de la tuile exige une pente > 0
(garde-fou v47 anti « 30 h 30 ») — or le capteur 0x2FC rapporte des degrés
**entiers** : la première tranche (12 → 13 °C) prend 2,8-5,4 min à ~4-5 kW
(modèle appris) → aucun signal pendant 3-5 min. Correctif v48 : **troisième
repli** dans `preheatEtaText()` — estimation par mini-table du modèle appris
(≤ 14 °C : 3,0 min/°C ; 15-17 : 3,7 ; ≥ 18 : 4,5), affichée
« consigne 21 °C dans ≈ N min (estimée) » ; la mesure (daemon ou pente)
reprend la main dès qu'elle est lisible, le mot « estimée » disparaît.
Côté tuile seul, daemon intact, garde-fous conservés. Check QML 4/4.
**INJECTÉE le 29/12 avec la 4bis (lot v48, un seul GO)** : md5 `88bf66b3`
des deux côtés, baseline `4df4b43c` / 1 process vérifiée, backup
`BatteriePage.qml.avant-v48-20261229.qml` à bord, capture de contrôle
`verif-v48.png` (274 Ko, écran vivant).



## 4bis. INTÉGRÉ (local, v48) — bouton inactif pendant un preheat véhicule (REX 29/12)

REX propriétaire (preheat AA/Maps, ~3 min de test) : chip
« ● actif (véhicule) » correct, textes et états du bouton corrects en usage
normal — mais le bouton restait bleu et cliquable « Start preheat » pendant
que le BMS chauffait déjà : un appui aurait envoyé une demande redondante.
C'était la décision du matin (« on affiche, on ne commande pas ») :
**révisée au vu du réel**. Correctif v48 : `phButtonEnabled()` refuse
l'activation tant que `phPrecondConfirmed && !phOn` (preheat du véhicule,
pas le nôtre) ; réactivation automatique par la garde de fraîcheur 5 s de
`phPrecondConfirmed` quand le BMS relâche. NOTRE preheat garde son bouton
Stop (phOn vrai en même temps que phPrecondConfirmed — la garde ne mord
pas). Porte ouverte plus tard : « Stop » sur un preheat véhicule si le
daemon s'avère un jour capable d'arrêter proprement une chauffe BMS
(testable). Check QML 4/4. **INJECTÉE le 29/12 avec la 4 (lot v48, un
GO)** — voir la note d'injection en section 4. Le propriétaire validera en
réel : bouton inactif pendant un preheat AA/BMS, re-disponible après
l'arrêt auto (≤ 5 s si AA relâche avant consigne ; quand la T° redescend
sous 21 °C si la consigne est atteinte).

## 5. INTÉGRÉ (local, v47) — la fourchette d'ETA s'affiche enfin

**Constat** : le daemon calcule une fourchette (`eta_low_s` = 0,8×, `eta_high_s` = 1,25×) ;
la page la stockait (`phEtaLowS/phEtaHighS`) et ne l'affichait jamais (4 occurrences dans le
fichier, toutes des déclarations/assignations).

**Changement** (v47) : dans la branche daemon de `preheatEtaText()`, si les deux bornes sont
valides, distinctes après arrondi et tiennent sous 1 h →
« consigne 21 °C dans **24–38 min** ». Sinon (bornes égales, ≥ 1 h) → affichage au point
unique inchangé. La branche pente locale garde son « ≈ » (pas d'invention de précision).

**md5** : `e07d477d` (après statut véhicule) → `d4b08335`. Sauvegarde :
`BatteriePage.avant-fix-eta-fourchette-20261229.qml` (md5 `e07d477d`).
**Test** : `check-qml-local.sh` → 4 fichiers OK. Place vérifiée : la ligne ETA dispose de
~720 px dans la carte température (`graphW` 1120 − x 400), le texte tient.

## 6. DÉCISION — code mort laissé en place

`clearSoc()` / `clearTemp()` (BattMon.qml) ne sont appelées nulle part : code mort inerte.
**Choix : ne pas toucher BattMon** — son md5 reste identique à la voiture (`b62558ed`), donc
l'injection v47 ne porte que sur `BatteriePage.qml` (surface minimale). Si une fonction
« reset » est voulue un jour, elles sont prêtes ; sinon elles partiront lors d'une future
version qui touchera BattMon de toute façon.

**Récap de la chaîne BatteriePage.qml (v47)** : `7ba0ce6d` (voiture) → `5a4f32af` (×60)
→ `4fcbcbf8` (rafraîchissement 2 s) → `085bc7c4` (ETA véhicule) → `792e3b96` (garde-fou)
→ `e07d477d` (statut véhicule) → `d4b08335` (fourchette ETA). Chaque étape a son
`.avant-fix-*-20261229.qml` daté.

## 7. INTÉGRÉ (local, v47) — redimensionnement des deux graphes (mockup validé)

**Demande** : agrandir le graphe du bas (traction), réduire celui du haut (T°), la carte T°
devenant **de la même hauteur que la box de gauche**.

**Changement** (v47) :
- `graphTempH: sideTileH` (nouvelle propriété, **liée** à la hauteur des boxes de gauche :
  158 px, et si la colonne gauche change un jour, le graphe suit) ;
- carte T° : `height: content.graphTempH` (243 → 158) ;
- carte puissance : `y: 373 → 284` (haut aligné carte SOC, écart 16 px comme la colonne
  gauche) et `graphH: 332` (243 → 332, +89).
Bas de page inchangé (616 → écran 707), colonnes gauche/droite intactes, tout l'intérieur
des deux cartes est relatif (canvas `height: parent.height - 42`) — rien d'autre ne bouge.

**Visuel validé** : `mockup-graphes-20261229.png` (overlay sur la capture du 06:17 ;
flèche jaune retirée à la demande, boxes de droite intactes).

**md5** : `d4b08335` (après fourchette) → `6d8ba8d3`. Sauvegarde :
`BatteriePage.avant-resize-graphes-20261229.qml` (md5 `d4b08335`).
**Test** : `check-qml-local.sh` → 4 fichiers OK.

## 8. RÉSOLU (v47) — bug « -NaN min » + refonte Tesla du graphe traction

Le bug « -NaN min » (index fractionnaire dans `drvKwHistT[idx]` → `undefined` → NaN)
disparaît mécaniquement : l'axe temps a été remplacé par un axe en kilomètres
(index entiers arrondis et bornés). Traitée ensemble avec la refonte demandée
(le propriétaire avait « plein de choses à dire » sur ce graphe) :

**Refonte Tesla (codée, visuel de contrôle `mockup-puissance-v47-20261229.png`,
données réelles du 25/12 — 20 derniers km, 340 pts) :**
- Remplissage DEGRADE deux tons coupé à l'axe zéro (v47.1, demande du
  29/12 : « ok avec un dégradé ») : ambre dense en haut (accélération
  franche) s'évanouissant près de l'axe (0,75 → 0,08), vert symétrique en
  régén (0,08 à l'axe → 0,75 au fond) — deux passages avec clip
  rectangulaire, même logique que le dégradé v26 de la branche charge.
  Crête fine 1,5 px colorée par signe, seulement
  si les segments font ≥ ~1 px (fenêtre 100 km de ville = ~7000 pts : la
  silhouette seule, comme Tesla).
- Ligne moyenne pointillée « moy. N kW » (moyenne SIGNÉE des échantillons
  VISIBLES de la fenêtre), pointillés dessinés à la main (v31.3 :
  `ctx.setLineDash` n'existe pas), étiquette sous la ligne si près du haut.
- Abscisses en km de session (drive.dist_km du daemon) : « 20 km … 0 km »,
  unité sur toutes les étiquettes (comme le visuel validé).
- Boutons zoom 20 / 50 / 100 km dans la barre de titre (visibles hors
  charge, hors rejeu), titre dynamique « · 20 km · ». Charge et rejeu :
  intacts (fenêtres en temps).
- Graphe vide tant qu'aucune session de route depuis le boot (« aucune
  route depuis le démarrage »), figé entre sessions, remis à zéro à chaque
  nouvelle session (détection : baisse de drive.t_rel_s ou de dist_km).

**Bug du traçage conditionné à l'ouverture de la tuile (28/12) — corrigé :**
l'échantillonnage traction est DÉPLACÉ dans BattMon (singleton vivant depuis
le boot) : `pushDrvSample(kw, km)` alimenté par le refresh() de BattMon,
Timer à 2 s pendant une session de route (`charging || driveActive`), plus
premier poll immédiat à la détection. La page ne pousse plus rien (un seul
collecteur). Fenêtre glissante portée à 4 h / 8000 pts (100 km de ville à
2 s ≈ 6000 pts ; l'ancienne limite 30 min / 901 pts ne couvrait pas le zoom
100 km). **Limite connue et assumée** : à l'arrêt BattMon sonde à 30 s → la
détection du DÉBUT de session peut garder jusqu'à ~30 s de retard (les
premiers ~30 s d'un trajet peuvent manquer ; le daemon les logue lui, dans
le CSV). panBy en traction réparé au passage (maxBack était calculé sur
kwHist, vide hors charge → le doigt ne faisait rien).

**Décision 7 (code mort clearSoc/clearTemp) révisée** : BattMon est de toute
façon touché par le correctif ci-dessus ; clearSoc/clearTemp restés tels
quels (hors sujet).

**Portage complet au rejeu d'une session de ROUTE (v47.2, QCM du 29/12 :
« portage complet v47 »)** : le rejeu route a désormais EXACTEMENT le même
look que le temps réel. Réalisation :
- charpente factorisée : `paintSignedKwCore(ctx, cw, ch, s, kmAt, gaps,
  emptyMsg)` partagée par le live (`paintDrvKw`, historiques BattMon) et
  le rejeu (`paintDrvReplayKw`, échantillons /drivehistory) ;
- km du rejeu reconstruits À LA CHARGE du fichier depuis `speed_kph`
  (index 5 des échantillons /drivehistory, champ déjà servi par le daemon,
  jamais exploité) : trapèzes comme le daemon, `dt` plafonné à 60 s pour
  ne pas combler les trous du log → `replayKmAt` (léger sous-comptage
  après une coupure contact, connu et assumé) ;
- trous de log > 180 s marqués d'un pont pointillé gris (héritage v41) +
  légende « trou du log » ; le rejeu de CHARGE garde son habillage
  d'origine (courbe AC/DC, axe en temps, fenêtre 600 s) ;
- boutons 20/50/100 km visibles aussi en rejeu route (`kmZoomVisible`),
  titre « · 20 km · traction » ; pan du rejeu route aligné sur le live
  (balayage jusqu'au début de session, pas limité à 20 échantillons).

**md5** : BatteriePage `6d8ba8d3` → `b677a9c9` (v47 dégradé plein) →
`722d7709` (v47.1 dégradé) → `20c79387` (v47.2 portage rejeu) →
`e5a44bf1` (FAUTIF — écran noir) → **`ce2f1787` (à bord, corrigé)** ;
BattMon `b62558ed` → `05296e78` (à bord).

**INCIDENT écran noir du 29/12 (v47.2, cause et remède)** : une parenthèse
de commentaire échappée de son `//` (ligne 2967) rendait le QML
non-parsable → l'app tournait mais n'affichait rien. Deux enseignements :
1. `check-qml-local.sh` durci — le filtre attrape maintenant « expected
   token » et « non-comment » (l'erreur passait à travers l'ancien filtre) ;
2. détection à distance fiable : `weston-screenshooter` (CWD=/tmp,
   XDG_RUNTIME_DIR=/var/run/user/root, WAYLAND_DISPLAY=wayland-0) → une
   capture de ~4 Ko = écran noir, ~250 Ko = écran vivant.
Correctif injecté sur GO explicite du propriétaire (AP mode 10.10.0.1) :
md5 des deux côtés `ce2f1787`, relance PID 27973, capture de contrôle
`verif-fix2-v472.png` (nav au premier plan — l'écran est vivant ; la page
Batterie reste à vérifier à l'œil par le propriétaire).
Règle renforcée à la demande du propriétaire : AUCUNE injection sans GO
explicite, y compris les correctifs que l'agent juge urgents.

**Décision remplissage (29/12, après les captures réelles 20/50 km)** : le
délavé des fenêtres 50/100 km (échelle étirée → la masse de la courbe tombe
dans la zone transparente du dégradé) a été montré au propriétaire avec 3
options (A actuel / B dégradé doux 0.75→0.45 / C plat 0.60 —
`mockup-alphas-20261229.png`) : **choix A, inchangé**. Le dégradé
0.75 → 0.08 reste tel quel sur toutes les fenêtres. Sujet clos.

**Correctif crête INJECTÉ (v47.3, GO du 29/12 08:47)** : décimation
adaptative de la crête (au lieu de la suppression au-delà de ~1000 échant.)
— plus de crête qui disparaît au balayage des sections lentes. Procédure
anti-écran-noir respectée : check local durci 4/4 (`59d9c1bd`), baseline
à bord vérifiée (`ce2f1787` / `05296e78`, 1 process), injection, md5 des
deux côtés `59d9c1bd`, relance, capture de contrôle
`verif-v473-0847.png` (388 Ko = écran vivant ; ~4 Ko = noir).
**Chaîne à bord** : BatteriePage `59d9c1bd` (v47.3) ; BattMon `05296e78`.

## 8 bis. EN ATTENTE — rejeu T° au dégradé tempColor (v47.4, local)

Demande du 29/12 : le rejeu de la carte T° trace une courbe ambre UNIE,
alors que le live colore chaque segment avec le dégradé défini
(`tempColor` : bleu foncé -10 → bleu clair 20 → vert 21 → jaune ~30 →
rouge 40). Codé : le rejeu T° reprend le rendu live exact — remplissage
doux v26 + courbe 2 px par segment en tempColor + points colorés ;
ponts pointillés conservés (trous > 180 s / reconstruits v41). S'applique
aux rejeux route ET charge (même sémantique T°).
Mockup validable : `mockup-temp-rejeu-20261229.png` (vraie session du
25/12, T° 32 → 17 °C — jaune → vert → bleu le long de la courbe).
md5 local `25ead4b5`, check 4/4. **Pas injecté — GO requis.**

**v47.5 (même lot, GO unique) — échelle du graphe puissance sur la MASSE** :
demande du 29/12 (« un pic de 160 kW adapte l'échelle et déforme le reste »)
— QCM : **B retenu**. Le p98 des |kw| VISIBLES commande l'échelle (un pic
bref ne l'étire plus) ; le pic sortant du cadre est marqué : triangle au
bord (ambre dessus / vert dessous, 1 par amas ≥ 10 px) + étiquette
« ▲ pic N kW hors cadre ». Un pic soutenu (2 % du temps de la fenêtre)
étire toujours l'axe. Crête rognaée au cadre (save/clip/restore).
Appliqué au direct ET au rejeu (charpente commune). Réel de la fenêtre
50 km du 25/12 : ±150 → ±75 (`mockup-echelle-20261229.png`).
md5 local `8fd9f304`, check 4/4. **Pas injecté — GO requis (lot v47.4 +
v47.5 = un seul fichier BatteriePage.qml).**

**v47.6 (même lot) — remplissage T° qui suit la donnée** : QCM du 29/12,
**P2 retenu** : le fill sous la courbe T° prend la couleur de la donnée —
tranches verticales décimées (~1 / 2 px), chacune peinte à la tempColor de
sa portion de courbe, alpha 0,16 (jaune sous le chaud, bleu sous le froid).
Avant : fill fixe teal→bleu (v26). Appliqué au LIVE et au rejeu
(`mockup-temp-remplissage-20261229.png` — P2 au centre).
md5 local `64fb3b93`, check 4/4. **Pas injecté — GO requis.**

**LOT EN ATTENTE D'INJECTION (un GO = un fichier BatteriePage.qml)** :
v47.4 (rejeu T° tempColor) + v47.5 (échelle masse p98) + v47.6 (fill T°
suivant la donnée) — md5 à injecter `64fb3b93`.

**LOT INJECTÉ (GO du 29/12 09:00 « GO si pas de bug écran noir »)** :
check durci 4/4, baseline à bord vérifiée (`59d9c1bd` / `05296e78`,
1 process), injection, md5 des deux côtés `64fb3b93`, relance, capture de
contrôle `verif-v476-0856.png` (374 Ko = écran vivant, carrousel normal).
**Chaîne à bord** : BatteriePage `64fb3b93` (v47.4+5+6) ; BattMon `05296e78`.
Reste à valider à l'œil : rejeu T° en tempColor + fill suivant la donnée
(live et rejeu), échelle p98 du graphe puissance avec marqueurs ▲.

**v47.7 (local, EN ATTENTE DE GO) — rejeu fluide** (remontée du 29/12 :
« le rejeu est lent, trop de points ? »). Trois optimisations :
1. décimation d'affichage au CHARGEMENT du rejeu : ~1200 points max
   (chaque groupe de 7 garde son 1er point + son |kw| max — les pics
   survivent ; validé sur la vraie session : 4058 → 1033 pts, pic
   160 kW préservé, le CSV reste intact) ;
2. tracé T° du rejeu décimé (~1 segment / 2 px) ;
3. le timer 1 s de la page ne repeint plus les trois canevas en rejeu
   (données figées — repeint au pan/zoom/chargement uniquement).
md5 local `7145263d`, check 4/4. **Pas injecté — GO requis.**

**v47.7 INJECTÉE (GO du 29/12 09:20)** : baseline vérifiée (`64fb3b93`,
1 process), md5 des deux côtés `7145263d`, relance, capture de contrôle
`verif-v477-0920.png` (376 Ko = écran vivant).
**Chaîne à bord** : BatteriePage `7145263d` (v47.4→7.7) ; BattMon `05296e78`.
Chaîne complète BatteriePage (v47) : `7ba0ce6d` (voiture) → `5a4f32af` (×60)
→ `4fcbcbf8` (rafraîchissement 2 s) → `085bc7c4` (ETA véhicule) → `792e3b96`
(garde-fou) → `e07d477d` (statut véhicule) → `d4b08335` (fourchette ETA) →
`6d8ba8d3` (redimensionnement graphes) → `b677a9c9` (graphe traction v47)
→ `722d7709` (v47.1 remplissage dégradé) → `20c79387` (v47.2 portage rejeu
route).
Sauvegardes : `BatteriePage.avant-graphe-km-20261229.qml` (md5 `6d8ba8d3`),
`BattMon.avant-graphe-km-20261229.qml` (md5 `b62558ed`).
**Test** : `check-qml-local.sh` → 4 fichiers OK. **Injection au GO : DEUX
fichiers** (BatteriePage.qml + component/battmon/BattMon.qml).

## 9. DETTES — voiture rallumée (rien de faisable hors ligne)

- `TetrisGame.qml` — **Fait le 29/12** : les trois fichiers Tetris (`TetrisGame.qml` md5 `6c458dfa`, `TetrisPanel.qml` `7c00af6e`, `component/TetrisTile.qml` `56b39e73`, tous datés 23/12 à bord) rapatriés sur PC dans `Desktop/rapatriement-tetris-20261229/` (CABLAGE-TETRIS.txt : md5 + lignes de câblage QHMI). L'attendu `9e2afd60` n'était pas à bord sous cette empreinte — c'est l'état 23/12 de la voiture qui fait foi.
- Source du daemon v46 (`2026-12-26.1`) : absente du PC, seul le binaire `67308742` est là → récupérer le source ou relire les constantes dans le binaire (20 kW, 30 min, 24 h, 8 Mo, 90 s, 5 km/h, 15 s).
- `QHMI_HomeScreenMain_Advanced.qml` : jamais tiré de la voiture (copie 27/12 disponible, probablement identique). **Fait le 29/12** : récupéré dans le paquet de restauration (zip du 29/12, `arborescence/` + `archive/`).
- **Horodatage des logs du daemon (PRÊT, pas de GO — 29/12)** : deux constats au dépouillement du jour. (a) `daemon.log` n'a AUCUN horodatage (le service fait un bête `>> daemon.log`) — impossible de dater une ligne. (b) Les noms de fichiers de session (`drive_AAAAMMJJ_HHMMSS.csv`) sont en UTC : le système est en fuseau UTC depuis le 27/12 04:33 (`/etc/localtime -> Universal`, vestige probable des corrections d'horloge de la session wifi/AA) — décalage −1 h en hiver, −2 h en été. **Diagnostic complet** : le noyau est À L'HEURE (29/12 : voiture 10:43:33 UTC = 11:43:32 PC, à la seconde près), les epoch sont sains, l'affichage du menu Rejouer est juste — seul l'écrit clair du daemon (noms, log) est décalé. **Correctif prêt** (sauvegarde `.avant-horodatage-*` du service, puis daemon-reload + restart) : dans `/etc/systemd/system/battery-daemon.service`, remplacer `exec ... >> /rw_data/battery/daemon.log 2>&1` par `... 2>&1 | while IFS= read -r l; do echo "$(TZ=Europe/Paris date "+%F %T") $l"; done >> /rw_data/battery/daemon.log` — chaque ligne préfixée de l'heure locale, le système reste en UTC. **À vérifier avant application** : l'existence de `/usr/share/zoneinfo/Europe/Paris` à bord ; élucider pourquoi le système est passé en UTC le 27/12 (ne pas toucher à `/etc/localtime` sans ça). Les noms de fichiers de session resteront en UTC quoi qu'il arrive (générés par le binaire, source perdue) — cosmétique, le tri reste correct.

## 10. TETRIS — v42.8 : bouton Quitter côté conducteur (29/12)

- Constat (propriétaire) : en mode 1 joueur, le bouton « Quitter » (`x:1740`,
  haut droite de `TetrisPanel.qml`) est COUVERT par le masque d'invitation
  Joueur 2 (Rectangle z:10 ancré sur rightGame) — il fallait d'abord toucher
  la moitié Joueur 2 pour pouvoir quitter.
- Correctif v42.8 : `TetrisPanel.qml` seul. `quitButton` déplacé `x:1740` →
  `x:65` (côté conducteur, aligné sur le jeu Joueur 1 ; coin libre du jeu :
  terrain à x:320 interne, commandes à y:290, titre DUEL centré ~x:960).
  En-tête 42.7 → 42.8. Le libellé reste « Quitter ».
- Vérif : qmlscene offscreen (stubs batterie, arbre-test) sur TetrisPanel +
  TetrisGame + TetrisTile → 3 OK. Aucune collision géométrique.
- À bord : backup `TetrisPanel.qml.avant-v428-20261229.qml` (md5 `7c00af6e`),
  v42.8 md5 `f4fc5a9d` (3375 octets, CRLF comme à bord). Relances AppHomeScreen :
  captures avant/après 385 Ko / 273 Ko / 275 Ko — écran vivant. Pas de cache QML
  à bord (pas de /root/.cache).
- Rappels d'injection appris ce jour : (a) `/` (ext4 mmcblk0p3) était repassé
  ro depuis les injections batterie du matin — `mount -o remount,rw /` avant
  écriture, remis ro après (le remount de /app seul échoue : /app est sur /).
  (b) `pkill -f AppHomeScreen` se tue LUI-MÊME (le motif matche la ligne de
  commande du shell ssh) → utiliser `kill $(pidof AppHomeScreen)`.
  (c) pas de sftp-server à bord → scp impossible, passer par `ssh cat` dans
  les deux sens (md5 identiques prouvés).

## 11. SYSTEME — OTA-block + auto-accept disclaimer (29/12)

Les deux en dur, sans interface : un service systemd + un QML patché.

- **OTA block** : l'OTA passe par `AppDMClient` (`/app/bin/AppDMClient`, lancé par
  AppLauncher, pas de service systemd). Interface D-Bus session
  `com.lge.hkmc.avn.upgrade.fota.fotaInterface`, path `/com/lge/hkmc/avn/appfunc/AppDMClient` :
  `setOFFlineMode(int32:1)` = mode offline (préserve Bluelink, eCall/SOS, maj USB) ;
  `GetOTAEnableStatus` = support OTA de la région (1 en Europe), PAS l'état offline.
  Logs : `/log_data/AppUpgrade/fota/DMClient.log`. Persistence :
  `/rw_data/scripts/ota-block.sh` (watcher, un appel toutes les 30 s — CPU négligeable ;
  le bus session est lu dans `/proc/<pid>/environ` d'AppDMClient car le socket change à
  chaque boot) + `/etc/systemd/system/ota-block.service` (enabled, Nice 19, restart auto).
  Preuve 14:09 : `mode : 1 , m_bOfflineMode : true` → « Currently Offline », result 0.
  Rollback : `systemctl disable --now ota-block` + rm du script.
  **Piège** : fichiers poussés en CRLF → `syntax error` du shell à bord — toujours
  `tr -d '\r'` + `sh -n` avant enable.
- **Auto-accept disclaimer** : l'écran d'accord du boot est
  `/app/share/AppStandbyClock/qml_eco3.0/Screen_AppStandbyClock_Confirm.qml` (LF à bord).
  Patch : `Timer autoAcceptAgree` (800 ms, repeat) →
  `QML_Handler.qmlSendEvtKey(HMIEVENTS.KEY_EVT_CONFIRMSCREEN_BUTTON_CONFIRM_CLICKED)` —
  le même événement que le bouton AGREE ; l'acceptation ferme l'écran et détruit le
  timer. Effet : disclaimer visible ~1 s au boot puis auto-accepté. Backup
  `.avant-autodiscl-20261229.qml` (md5 `969e5a57`), patché md5 `67e81901`. Test à
  chaud : relance de l'appli (kill pidof, respawn par AppLauncher) charge le QML
  sans crash mais ne réaffiche PAS l'écran confirm (boot only) — verdict réel au
  prochain boot. Rollback : restaurer le `.avant-*` (remount rw).
- Sources locales : scratchpad session `chantier-disclaimer-ota/` (Confirm.qml patché,
  ota-block.sh, ota-block.service, captures discl-t2/t5.png).

## 12. ICONES WIFI DYNAMIQUES — v3 calque icone-dc-ui (30/12)

- Demande : l'icône client reflète la force du signal — 5 états (0-4 arches),
  éventail vers le haut, teal `#22C8CD` (la couleur exacte des icônes, extraite des
  PNG : `#22C8CD`), l'icône reste affichée même ultra-faible (contour seul).
  L'icône AP inchangée (option A : binaire allumé/éteint, l'AP n'a pas de force propre).
- Réalisation : `icone-dc-ui/qml/HomeScreen/main.qml` — propriété `wifiRssi` lue du
  champ `signal` du status.json (le champ existait déjà : **zéro changement daemon**),
  l'Image client remplacée par un Canvas (4 arcs concentriques, allumés = f(seuils
  -50/-60/-70/-80 dBm), point de base toujours teal). Timer 3 s existant.
  Mockup PIL validé avant code (`mockup-forces-signal.png`).
- À bord : backup `main.qml.avant-v3-icone-20261229.qml`, poussé converti LF
  (md5 `e75e79a1`), HMI relancé, écran vivant. **Validé par le propriétaire**
  (2 arches à -67 dBm).
- Leçons : (a) les applis UI ne se lancent PAS en SSH — `wl_display invalid object`,
  l'AppManager compose ses surfaces lui-même, même env complet ; (b) le mode
  ingénieur du HU s'ouvre à la main : Paramètres → SW info → ~10 appuis → PIN
  `19480717` (communauté) ; (c) la bulle de charge du cluster = abandonnée pour
  l'instant (voir scratchpad chantier-bulle-charge-cluster.md).

## Injection (au GO) — rappel de la discipline maison

- QML : `cat` local → `ssh 'cat > /tmp/x'`, backup `.avant-*` daté à bord, remount rw/ro,
  purge du cache QML, sync, md5 des deux côtés, relance AppHomeScreen.
- Daemon : `systemctl stop` AVANT `cp -p` (ETXTBSY), puis start, vérif /status.
- Un fichier à la fois, verdict à l'écran entre chaque.
