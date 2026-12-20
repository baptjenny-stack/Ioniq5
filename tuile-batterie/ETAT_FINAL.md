# ETAT FINAL — Tweaks tuile/page Batterie — v24→v31 (injectées le 19-20/12, GO explicites)

## v31 — REJEU DES SESSIONS DC (le 20/12, GO explicites)
Demande : garder les logs au lieu de les écraser (horodatage, menu déroulant
dans le bouton Rejouer, 10 sessions en mémoire), enregistrement qui continue
contact coupé ; rejeu avec graphes (puissance/T°/mini-SOC), box session et
box coût (molette × énergie de la session) recalculées ; puis session fictive
et GO : « Ensuite tu as le GO pour envoyer l'historique crée et la nouvelle
fonction de rejeu. On a le mot Secours au cas ou cela ne convient pas. »

Déployé le 20/12 puis VALIDÉ TERRAIN (« ça a l'air OK ») :
- Daemon v3 (2026-12-20.3) : /rw_data/battery/battery_daemon md5 c7fa6c23
  (backup backup/battery_daemon.avant-rejeu-20261220) — nouveaux endpoints
  /sessions (liste + résumé : durée, kW max, énergie kWh, SOC début/fin) et
  /history (échantillons + start_epoch_ms ; fix buffer d'en-tête 96→128 qui
  tronquait start_epoch_ms des sessions closes). Pièges rencontrés : push
  `cat >` crée un fichier 600 → exit 126 au démarrage (fix chmod 755) ;
  cp sur binaire en cours = « Text file busy » (utiliser mv) ; ni curl ni
  wget à bord → tests HTTP par tunnel SSH (-L 18088:127.0.0.1:8088).
  Sessions écrites dans /voicememo/battmon/sessions/ (142 Mo ext4 dédiés,
  1 ligne / 30 s) — continue même contact coupé.
- QML BatteriePage v31 : md5 d4097fb1 (backup wifi/backup/
  BatteriePage.avant-rejeu-20261220.qml = e86f9fb4) — bouton Rejouer x640
  y22 (grisé si charge réelle), menu déroulant 10 sessions (date · durée ·
  kW max), chip « Historique · session … », 3 graphes en courbes grises
  #808991 (puissance à échelle propre, T° auto-échelle, mini-graphe SOC),
  box session grise + box coût = molette × énergie rejouée, molette INTACTE,
  pan désactivé pendant le rejeu, SOC % et tuiles restent live, auto-exit
  (timer 1 s) si vraie charge démarre. kill -15 AppHomeScreen (PID 5640).
- Session fictive : /voicememo/battmon/sessions/session_20261220_063210.csv
  md5 577fda23 (38 min, SOC 55,4→80,3 %, 147,8→56,4 kW, 63,79 kWh) —
  /sessions à bord renvoie bien le résumé complet.
- Sauvegarde SECOURSSSS INCHANGÉE (snapshot du 20/12 07:29, md5 87e3c489) —
  restauration uniquement sur confirmation utilisateur.
- GitHub baptjenny-stack/Ioniq5 (tuile-batterie/) : QML v31, main.qml
  déployé 1ebdbbfd (+ variante main.qml.test-icone-dc f640bfcc), daemon/src
  (source v3 : battery_daemon.c, battery_stats.c/.h, ses_section_new.c,
  Makefile), demo/session fictive, scripts/check_qml.py,
  visuel/mockup_rejouer_complet.png, README/ETAT_FINAL mis à jour.

## SYNCHRONISATION GITHUB — état final V1 (le 19/12, à la demande)
Demande : « Le projet tuile batterie est a l'etat final V1. purge mon depot
github des anciennes versions et verse notre projet dessus avec la derniere
capture jour et nuit et gif d'animation charge batterie » (jour = capture
v26, nuit = capture v30 ; « continue » = GO).
Dépôt github.com/baptjenny-stack/ioniq5-tuile-batterie (privé) : commit
b291b18 « V1 : état final du projet tuile + sous-menu Batterie » poussé sur
main (remplace l'état v20 1451a50), arbre vérifié par git ls-tree.
Contenu : qml/ (lanceur v28 5ace8229, page v30 e86f9fb4, tuile 8d264b80,
BattMon v22 6ad27bd7, qmldir afcc645a, images 0cb1cc23/e6f8ee51) ; visuel/
(capture_jour.png = ecran_v26_page_batterie, capture_nuit.png =
ecran_v30_page_batterie, animation_charge.gif = apercu_costbox_anim_v60) ;
ETAT_FINAL.md ; README.md réécrit V1 (md5 des 7 fichiers de prod, historique
condensé) ; scripts/install.sh V1 (lanceur inclus, archivage + retrait
battery SCOURGE, CORRECTIF : le filtre anti-écran-noir d'origine
`grep '\$Z'` ne matchait jamais — remplacé par le motif éprouvé `grep '$Z'`)
; package/tuile-batterie-v1.tar.gz (qml + install.sh + README).
Purgé du dépôt : apercu_page_v20.png, apercu_page_v36.png,
box_cout_anim_v20.gif, zoom_fond_v20.png, package/tuile-batterie-v20.tar.gz.

## INJECTION v30 — gris nocturne des box (le 19/12 17:43, GO explicite)
Demande : « sur le theme noir comme cela, ca ebloui en tant que conducteur de
la voiture, peux tu griser les fonds des box (ou je ne sais comment faire
sinon, propose) ». Diagnostic : la nuit les box restaient blanc opaque (v18,
volontaire) — ligne 67 boxColor #FFFFFF ; simulation sur la vraie capture
nocturne (cmp_nuit_gris.png : B4B4B4 vs 9E9E9E), utilisateur choisit B4B4B4.
Lot : HomeScreen/BatteriePage.qml SEUL (e86f9fb4) — thème nuit :
- boxColor #FFFFFF → #B4B4B4 (les 7 box ET les zones de tracé des deux
  graphes, qui n'ont pas de fond propre : leur blanc venait de boxColor) ;
- boutons Home et Kill log : #FFFFFF/#E6E6E6 → #B4B4B4/#9E9E9E la nuit
  (nouvelles propriétés btnBg / btnBgPressed) ;
- chips désactivées Start/Port blocked : #F1F6F8 → #B4B4B4 (btnBgDisabled).
Jour INCHANGÉ (#CCFFFFFF = blanc 80 %). Blancs conservés volontairement :
flèches des molettes, éclair du badge de charge, chiffres des tambours
(petits éléments non éblouissants). Textes noirs restés noirs (contraste OK
sur B4B4B4). check_v14 vert. Test offscreen (test_v30.sh) : 0 erreur propre,
md5 conforme, zone nettoyée.
Injection (inject_v30.sh) : backup BatteriePage.avant-v30 = 179f7f4d (v26,
inchangé v27-v29) → push → md5 distant = local (e86f9fb4) du 1er coup →
kill -15 → UI relancée → ecran_v30_injection.png : écran d'accueil sain en
thème nuit, PAS d'écran noir (page Batterie non ouverte au moment de la
capture). /tmp nettoyé. Capture de contrôle (le 19/12 17:46, page Batterie
ouverte par l'utilisateur, en charge AC 2.7 kW) : ecran_v30_page_batterie.png
— box, boutons et chips en gris B4B4B4, textes noirs lisibles, dégradés/
courbes/tambours/voiture inchangés. Utilisateur : « c'est parfait ».

## INJECTION v29 — retour du fond au niveau B moyen (le 19/12 17:27, GO explicite)
Demande : « on va revenir au fond d'ecran B (voiture filaire). Et GO autorisé ».
Lot : ioniq5_wire_bg.png SEUL (e6f8ee51) — retour au niveau B MOYEN
(traits -45 %, k=0.55) en remplacement du C fort v25 (25f6f57a). Le candidat B
était conservé (ioniq5_wire_bg_v25_b.png) ; asset local racine réaligné.
Test offscreen (test_v29.sh) : 0 erreur propre, md5 zone conforme, zone
nettoyée. Injection (inject_v29.sh) : backup ioniq5_wire_bg.avant-v29 =
25f6f57a (v25 C) → push → md5 distant = local du 1er coup → kill -15 → UI
relancée → ecran_v29_injection.png : page widget d'accueil saine (le fond B
se voit sur la page Batterie), PAS d'écran noir. /tmp nettoyé.

## INJECTION v28 — notre tuile à la place de battery (le 19/12 17:24, GO inclus dans la demande)
Suite du retrait v27 : le slot vide laissé par battery (customLayoutSlots
indice 0, page 3 col 1) n'était plus réclamé — les tuiles custom prennent
leur slot par INDICE FIXE dans le tableau des cases vides (firstEmptySlot :
battery=0, WiFi=1, Tweaks=2, Reboot=3, Batterie(nôtre)=4).
Lot : HomeScreen/QHMI_HomeScreenMain_Advanced.qml SEUL (5ace8229) — les 3
blocs BatterieTile (pages 0/1/2) passent de firstEmptySlot(4) à
firstEmptySlot(0). WiFi/Tweaks/Reboot inchangés (1/2/3) ; les cases restantes
deviennent des fins de rangée naturelles.
Test offscreen (test_v28.sh, baseline prod v27 vs v28) : erreurs propres
vides des deux côtés, delta vide, zone nettoyée.
Injection (inject_v28.sh) : backup lanceur .avant-v28 = 94a09749 (v27) →
push → md5 distant = local du 1er coup → kill -15 → UI relancée →
ecran_v28_injection.png : page 3 du lanceur, rangée 2 = Batterie (ex-place
battery), WiFi, Tweaks, Reboot — plus de trou au milieu, PAS d'écran noir.
/tmp nettoyé. NOTE : les étapes d'archivage SCOURGE du script (dérivé de
v27) n'avaient plus rien à faire — messages « No such file » attendus et
sans effet ; les archives .supprime-v27 existent déjà.

## RETRAIT v27 — tuile battery SCOURGE (le 19/12 17:20, GO inclus dans la demande)
Demande : « retire moi complètement la tuile battery de SCOURGE... on garde
notre tuile batterie à nous ». Identifiée : component/BatteryTile.qml
(en-tête « The SCOURGE Project contributors », icônes /app/share/AppHomeScreen/
battery/), instanciée 3 fois dans HomeScreen/QHMI_HomeScreenMain_Advanced.qml
(pages 0/1/2, slot = firstEmptySlot(0), ouvre batteryOverlay) + overlay
BatteryPage (ligne 783). Notre BatterieTile (slot 4, ouvre batterieOverlay)
et BatteriePage : INCHANGÉS.
Édition locale (cichier rapatrié par ssh cat, md5 37654a03 vérifié) :
3 blocs BatteryTile + bloc BatteryPage supprimés (884 → 838 lignes,
94a09749), accolades/parens équilibrées, 0 référence restante.
Test offscreen (test_v27.sh) AVEC BASELINE (1er test offscreen du lanceur) :
baseline prod et lanceur v27 ont le même profil — erreurs propres vides des
deux côtés, delta vide, zone nettoyée.
Injection (inject_v27.sh) : backup lanceur QHMI_HomeScreenMain_Advanced.qml
.avant-v27 = 37654a03 ; archivage SCOURGE dans /rw_data/wifi/backup/
(BatteryTile.qml.supprime-v27 = 6d2fd691, BatteryPage.qml.supprime-v27 =
37b104a3, battery-icons.supprime-v27/) puis retrait des 3 chemins de prod ;
push lanceur v27 → md5 distant = local du 1er coup ; kill -15 → UI relancée →
ecran_v27_injection.png : lanceur page 3, tuile battery ABSENTE, tuile
Batterie (à nous) présente avec live 10°C / 2.7 kW, PAS d'écran noir.
/tmp nettoyé.

## INJECTION v26 (le 19/12 17:13, GO inclus dans la demande)
Lot : HomeScreen/BatteriePage.qml SEUL (179f7f4d) — le dessous des courbes
des deux grands graphes adopte le style du mini-graphe SOC :
- T° batterie (2 h) : remplissage dégradé vertical sous la courbe
  createLinearGradient(0,16,0,baseY) rgba(31,179,160,0.30) ->
  rgba(19,177,225,0.04), tracé AVANT les segments colorés par température
  (courbe inchangée par-dessus).
- Puissance de recharge (10 min) : les barres solides AC/DC deviennent
  silhouette remplie en dégradé (mêmes couleurs/alpha que SOC) + ligne de
  crête 2,5 px colorée par mode (AC teal #1FB3A0 / DC bleu #13B1E1) ;
  gère les trous (kw<=0 ou mode vide) par runs continus.
Mock : apercu_page_v60.py (+ grad_fill PIL répliquant le dégradé QML) →
apercu_page_v60.png. check_v14 : vert. Test offscreen (test_v26.sh) :
0 erreur propre, md5 zone conforme, zone nettoyée.
Injection (inject_v26.sh) : backup BatteriePage.avant-v26 = 12bae637 (v24) →
push → md5 distant = local (179f7f4d) du 1er coup → kill -15 → UI relancée →
ecran_v26_injection.png : page Paramètres rendue normalement (page ouverte au
moment du redémarrage), PAS d'écran noir. /tmp nettoyé (récup par « ssh cat »,
pas de sftp-server).
NOTE : le remplissage T° apparaît dès 2 points dans la fenêtre 2 h (collecte
30 s à l'arrêt) ; le remplissage Puissance n'est visible qu'en charge.
Capture de contrôle (le 19/12 17:16, page Batterie ouverte par l'utilisateur,
EN CHARGE AC 2.7 kW) : ecran_v26_page_batterie.png — remplissage dégradé sous
la courbe T°, silhouette + ligne de crête teal sur le graphe Puissance,
tambours capsule 9.5.9, coût 0.64 €, PAS d'écran noir. /tmp nettoyé.

## INJECTION v24 (le 19/12 17:07, test offscreen vert puis GO)
Lot : HomeScreen/BatteriePage.qml SEUL — tambours de la molette prix/kWh
(box bas/droite) découpés en CAPSULE : onPaint du Canvas drum (Component
drumColumn, ~ligne 1445) — ctx.save() + clip rounded_rectangle rayon 9 autour
des fillRect (dégradé/ombrage/reflet + fenêtre + filets), ctx.restore() AVANT
le trait de bord (trait complet hors clip). Cause : le mock v47/v58 découpe
les coins (masque rayon 9) alors que le QML peignait le rectangle plein → sur
la voiture, coins carrés visibles depuis le fond filaire élargi v23.
Test offscreen (test_v24.sh) : 0 erreur propre (bruit usine seulement),
md5 zone conformes, zone /tmp/test_v24 nettoyée. check_v14 : vert.
Injection (inject_v24.sh) : backup BatteriePage.avant-v24 = 698e286d (v22) →
push → md5 distant = local (12bae637) du 1er coup → kill -15 → UI relancée →
ecran_v24_injection.png : page Batterie rendue, tambours en capsule (coins
transparents, fond visible derrière), PAS d'écran noir. /tmp nettoyé.
NOTE récup : pas de sftp-server sur la voiture → captures récupérées par flux
« ssh cat » (md5 identique de part et d'autre).

## INJECTION v25 (le 19/12 17:07, choix « C fort » puis GO)
Lot : ioniq5_wire_bg.png SEUL — traits filaires ÉCLAIRCIS de 60 % (remap
linéaire vers le blanc : new = 255 - (255-l)*k, k=0.40). Le PNG est opaque
(mode L, 1280x630) : l'« ajustement de transparence » se fait dans l'image,
QML et mock inchangés. Choix utilisateur parmi 3 candidats (A doux k=0.70,
B moyen k=0.55, C fort k=0.40) sur comparatif cmp_fond_v25.png — B staging
puis remplacé par C au GO (ioniq5_wire_bg_v25_b.png conservé).
Test offscreen (test_v25.sh) : 0 erreur propre (QML prod v24 en symlink dans
la zone), zone /tmp/test_v25 nettoyée.
Injection (inject_v25.sh) : backup ioniq5_wire_bg.avant-v25 = f859c15d (v23) →
push → md5 distant = local (25f6f57a) du 1er coup → kill -15 → UI relancée →
ecran_v25_injection.png : lanceur d'accueil rendu normalement (l'UI redémarre
sur le home), PAS d'écran noir. /tmp nettoyé.
Capture complémentaire (le 19/12 17:09, page Batterie ouverte par
l'utilisateur) : ecran_v25_page_batterie.png — fond filaire allégé C derrière
toutes les box, tambours molette en capsule, page complète, PAS d'écran noir.
Candidats conservés : ioniq5_wire_bg_v25_a/b/c.png (gen_fond_v25.py).

## ETAT PRODUCTION (après v24→v29, le 19/12 17:27)
- HomeScreen/QHMI_HomeScreenMain_Advanced.qml = 5ace8229 (v28 : battery
  SCOURGE retirée v27, notre Batterie déplacée à son slot indice 0 v28)
- HomeScreen/BatteriePage.qml = 179f7f4d (v22 + capsule v24 + remplissages v26)
- component/battmon/BattMon.qml = 6ad27bd7 (v22, inchangé)
- component/battmon/ioniq5_wire_bg.png = e6f8ee51 (v23 élargi + traits -45 %,
  niveau B moyen v29 ; le C fort v25 est dans ioniq5_wire_bg.avant-v29)
- component/BatterieTile.qml = intact (tuile à nous)
- RETIRÉS de prod (archivés dans /rw_data/wifi/backup/) : BatteryTile.qml,
  BatteryPage.qml, /app/share/AppHomeScreen/battery/.
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v24 = 698e286d (v22),
  ioniq5_wire_bg.avant-v25 = f859c15d (v23), BatteriePage.avant-v26 =
  12bae637 (v24), QHMI_..._Advanced.qml.avant-v27 = 37654a03,
  QHMI_..._Advanced.qml.avant-v28 = 94a09749, ioniq5_wire_bg.avant-v29 =
  25f6f57a, + 3 archives SCOURGE (.supprime-v27).
- GitHub : rien poussé (règle).

## INJECTION v23 (le 19/12 16:48, GO inclus dans la demande)
Lot : ioniq5_wire_bg.png SEUL — fond filaire ÉLARGI (zoom uniforme x1.2,
recentré cy=480 : voiture ~87 % de la largeur du cadre contre ~72 %, entière
verticalement, lignes de sol toujours plein cadre). BatteriePage.qml (v22) et
BattMon.qml (v22) INCHANGÉS. Test offscreen (test_v23.sh) : 0 erreur propre.
Injection (inject_v23.sh) : backup ioniq5_wire_bg.avant-v23 = e66af59a (v19)
→ push → md5 distant = local (f859c15d) du 1er coup → kill -15 → UI relancée
→ ecran_v23_injection.png : app VE rendue normalement (l'UI a redémarré sur
l'app ouverte), PAS d'écran noir. /tmp nettoyé.
Copie locale de l'ancien fond : ioniq5_wire_bg_v19_backup.png.

## INJECTION v22 = v21+v22 (le 19/12 16:45, test offscreen vert puis GO)
Lot : HomeScreen/BatteriePage.qml (v21 recolorations + v22 SOC permanent/
balayage/dégradés) + component/battmon/BattMon.qml (v22 : collecte SOC
permanente horodatée 2 h) + ioniq5_wire_bg.png (repoussé à l'identique v19).
Test offscreen (test_v22.sh) AVANT injection : 0 erreur propre, bruit usine
seulement (HMIEVENTS/AppHome_Enum/OpenGL). GO utilisateur explicite (« et GO
injection »).
Injection (inject_v22.sh) : backups BatteriePage.avant-v22 = cd2268a9 (v20),
BattMon.avant-v22 = 1dca85b9 (v15) → push tar → md5 distants = locaux du 1er
coup (698e286d / 6ad27bd7 / e66af59a) → remount ro → kill -15 → UI relancée →
ecran_v22_injection.png : home rendu normalement en thème jour (16:45), PAS
d'écran noir. /tmp voiture nettoyé (cap_v22.png supprimée).

## Contenu de v21 (inclus dans le BatteriePage v22 injecté)
Recolorisation des valeurs selon le dégradé « Mémos vocaux » (#1FB3A0 haut /
#1EC1D1 milieu / #13B1E1 bas) — T° tile (thermique), SOC cyan, puissance bleu,
valeurs session teal, coût estimé bleu ; ETA preheat « Consigne 21 °C »
repasse en orange #D97706.

## Contenu de v22 (page + BattMon)
- SOC collecté en PERMANENCE (pushSoc horodaté, rétention 2 h socKeepMs, plus
  de vidage en fin de charge ; pente SOC sur horodatages ; Kill log vide tout).
- Mini-graphe SOC : fenêtre 2 h horodatée, courbe bleue #13B1E1 2,5 px,
  remplissage dégradé teal→bleu doux, repaint 1 s.
- Balayage dédié box SOC (socBackOffset/socFollowLive, garde ~20 pts, valeur
  = point survolé, « ●  Direct » cliquable ; indépendant des grands graphes).
- Valeurs live « 13 °C » / « 2.7 kW » des titres de graphes en dégradé
  vertical (Canvas + QText mesureur invisible).
- Titre graphe puissance : « AC vert » #1FB3A0 / « DC bleu » #13B1E1 (Row).
- Statut session : seul « fin ≈ hh h mm » en dégradé, reste noir.
- Pastille preheat : une couleur par état (10 états, texte coloré jour+nuit).

## Production v23 (md5 vérifiés après push, le 19/12 16:48)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 698e286df759d2baf23d688ef49bf64d (v22)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 6ad27bd7308c04cf434a5c4a5a681593 (v22)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_wire_bg.png = f859c15d8a1fbc022ebd2dd3927cdf2a (v23, élargi x1.2)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v22 (= v20 cd2268a9),
  BattMon.avant-v22 (= v15 1dca85b9) + tous les précédents.
- GitHub : NON synchronisé (repo local 1451a50 = v20) — synchro prévue à la
  fin du chantier menu+tuile (règle utilisateur).

## INJECTION v20 (le 19/12, validée par le verrou anti-écran-noir)
Lot : BatteriePage.qml SEUL (fond filaire, BattMon, tuile, qmldir inchangés).
Changement unique : TOUS les textes de la page passent en noir #000000 —
42 sites : titres de boxes (#8A8A8A), valeurs (#222222), libellés/hints
(#999999, #BBBBBB), titres de graphes (#555555), ETA preheat (#D97706), valeurs
live colorées (tempColor/teal/cyan → noir), textes canvas des axes
(fillStyle #555555), labels Home/Kill log (normalTextColor → noir), états
inactifs des boutons trappe/preheat (#04151D → #000000).
Exceptions de lisibilité (CONSERVÉES en blanc) : chiffres du tambour molette
(fenêtre sombre + fantômes #C6EAE3), labels des boutons à l'état actif
(teal/cyan, ternaires d'origine).
Nuit : textes des boxes = noir sur boxes blanches opaques (OK) ; titre,
sous-titre et pastille preheat (posés sur le fond de page sombre) gardent les
couleurs thème la nuit via root.pageNight (ternaires).
Mock v52 (apercu_page_v52.png). Checks statiques verts. Test offscreen AVANT
injection (test_v20.sh) : 0 erreur propre, bruit usine seulement.
GO utilisateur inclus dans la demande (« mets tous les textes … et injecte »)
→ injection (inject_v20.sh) → backup BatteriePage.avant-v20 = 30e700d9 (la
v19) → push → md5 distant = local du 1er coup (cd2268a9) → kill -15 → UI
relancée → ecran_v20_injection.png : home en thème NUIT rendu normalement
(16:07), PAS d'écran noir (la voiture était en thème nuit au moment de la
capture — comportement nuit v19/v20 applicable : fond masqué, boxes blanches,
textes noirs). /tmp voiture nettoyé (capture).

## Production v20 (md5 vérifiés après push, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = cd2268a906d7163cd1c7eca97bf395d8 (v20)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_wire_bg.png = e66af59a090a57af922a95370dd76557 (v19, 1280×630, INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 1dca85b91d191e2f787cf1f582100fde (INCHANGÉ v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v20 (= v19 30e700d9),
  BatteriePage.avant-v19 (= v18 3182bf38) + tous les précédents.

## INJECTION v19 (le 19/12 — remplacée par la v20, GO explicite)
Lot : BatteriePage.qml + ioniq5_wire_bg.png (régénéré 1280×630, 253 Ko).
BattMon (v15), tuile (v12), qmldir, image voiture inchangés.
Changement unique : le fond d'écran filaire (posé en v18 dans la zone des
graphes y 110..616) passe sur TOUTE la page — Image plein cadre
(anchors.fill, fillMode Stretch) déclarée après le fond thème Q_ThemeImage et
avant la MouseArea (z 1) et le contenu (z 2). La nuit il reste masqué et les
boxes repassent en blanc opaque (aspect v17 exact) — logique pageNight/boxColor
de la v18 conservée à l'identique.
Contexte : v18 injectée plus tôt (filaire zone graphes + molette dégradée
« Mémos vocaux » + câble branché arrière gauche sur la carrosserie + boxes 80 %
le jour). L'utilisateur avait choisi la photo studio (mock v50) puis est
revenu au filaire : « on va injecter la V49 (filaire). tu as le GO » →
injection v18. Ensuite : « la photo de la v49 mais sur toute la largeur du
menu » → v19 plein cadre.
stage_v19 : BatteriePage.qml md5 30e700d9… (LF) + ioniq5_wire_bg.png
e66af59a…. Checks statiques verts. Test offscreen AVANT injection
(test_v19.sh, zone /tmp/test_v19, poussée des 2 fichiers) : 0 erreur propre,
bruit usine seulement. GO utilisateur (« et GO ») → injection (inject_v19.sh)
→ backup BatteriePage.avant-v19 = 3182bf38 (la v18) → push des 2 fichiers →
md5 distant = local du 1er coup (QML 30e700d9, PNG e66af59a) → kill -15 → UI
relancée → ecran_v19_injection.png : page VE (74 %, 238 km) rendue
normalement, PAS d'écran noir. /tmp voiture nettoyé (capture).

## Production à l'époque de la v19 (remplacée par la v20, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 30e700d960c5225fe7719b1452ee9192 (v19)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_wire_bg.png = e66af59a090a57af922a95370dd76557 (v19, 1280×630)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 1dca85b91d191e2f787cf1f582100fde (INCHANGÉ v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v19 (= v18 3182bf38),
  BatteriePage.avant-v18 (= v17 98945c3d) + tous les précédents.

## INJECTION v18 (le 19/12 — remplacée par la v19, GO explicite)
Lot : BatteriePage.qml + NOUVEAU component/battmon/ioniq5_wire_bg.png (195 Ko,
niveaux de gris). BattMon (v15), tuile (v12), qmldir, image voiture inchangés.
Changements :
1. Molette (tambour coût) : dégradé remplacé par les 3 stops exacts mesurés sur
   l'icône « Mémos vocaux » — #1FB3A0 (haut) / #1EC1D1 (milieu) / #13B1E1 (bas) ;
   ombrage cylindre, fenêtre sombre et bords conservés.
2. Câble recharge : branché côté visible (arrière gauche du véhicule rendu),
   point de fiche à 96 % de la longueur / 37 % de la hauteur de l'image voiture
   (au-dessus de la verticale de la roue arrière) ; câble + impulsions
   DÉPLACÉS APRÈS carWrap dans le z-order pour passer SUR la carrosserie
   (avant, la fiche était cachée derrière).
3. Fond d'écran filaire : Image étirée (fillMode Stretch) du haut du graphe
   température (y 110) au bas du graphe puissance (y 616), toute la largeur,
   dessinée derrière toutes les boxes.
4. Boxes de la zone (3 tuiles gauche, 2 graphes, session, coût) : blanc 80 %
   #CCFFFFFF le JOUR pour laisser deviner le filaire.
5. Thème jour/nuit (demande utilisateur) : détection type page battery SCOURGE
   (AppHomeModel.dayLightSuffix !== "#GUI_DAY", undefined → jour) ; la NUIT le
   fond filaire est masqué et les 7 boxes repassent en blanc opaque
   (aspect v17 exact).
Échanges avec l'utilisateur : mock filaire (v49) validé, mock photo studio
(v50) proposé puis écarté — « on va injecter la V49 (filaire). tu as le GO ».
stage_v18 : BatteriePage.qml md5 3182bf38… (LF) + ioniq5_wire_bg.png
e6637876…. Checks statiques verts. Test offscreen AVANT injection
(test_v18.sh, zone /tmp/test_v18, poussée des 2 fichiers) : 0 erreur propre,
bruit usine seulement. GO utilisateur → injection (inject_v18.sh) → backup
BatteriePage.avant-v18 = 98945c3d (la v17) → push des 2 fichiers → md5
distant = local du 1er coup (QML 3182bf38, PNG e6637876) → kill -15 → UI
relancée → ecran_v18_injection.png : écran home rendu normalement (16:01,
sam. 19/12), PAS d'écran noir. /tmp voiture nettoyé (capture).

## Production à l'époque de la v18 (remplacée par la v19, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 3182bf38bf84fc8bdb69706c0e82acd1 (v18)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_wire_bg.png = e66378768ac5aba7246f16b6bb0e0b34 (NOUVEAU v18)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 1dca85b91d191e2f787cf1f582100fde (INCHANGÉ v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v18 (= v17 98945c3d),
  BatteriePage.avant-v17 (= v16 69fbc49b) + tous les précédents.

## INJECTION v17 (le 19/12 — remplacée par la v18, GO explicite)
Lot : BatteriePage.qml SEUL (BattMon, tuile, qmldir, image inchangés).
Changements : logo € flottant (x 204/y 36, posé en v16) RETIRÉ ; titre de la
box coût « Coût de la recharge » complété en « Coût de la recharge  €/kW »
(même police 17 grise #8A8A8A). Molettes, voiture 280×166, halo/badge/câble
intacts. Mock v41 (apercu_page_v41.png, zoom_costbox_v41.png,
apercu_costbox_anim_v41.gif).
Pincette : lors de la suppression du bloc € dans BatteriePage.qml, un edit a
inséré par erreur un fragment de QText non fermé à la place du commentaire
« voiture 3D » — détecté immédiatement (relecture), réparé, checks statiques
verts avant staging. stage_v17 md5 98945c3d… (LF), diff v16→v17 vérifié :
2 hunk seulement (titre + suppression €).
Test offscreen AVANT injection (test_v17.sh, zone /tmp/test_v17) : 0 erreur
propre, bruit usine seulement. GO utilisateur (« la voiture est GO ») →
injection (inject_v17.sh) → backup BatteriePage.avant-v17 = 69fbc49b (la v16)
→ push → md5 distant = local du 1er coup → kill -15 → UI relancée →
capture_v17_home.png : écran VE (80 %, 272 km) rendu normalement, PAS d'écran
noir. /tmp voiture nettoyé.

## Production à l'époque de la v17 (remplacée par la v18, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 98945c3db63eb1765bf7da7057974712 (v17)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 1dca85b91d191e2f787cf1f582100fde (INCHANGÉ v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v17 (= v16 69fbc49b),
  BatteriePage.avant-v16 (= v15 422671c2) + tous les précédents.

## INJECTION v16 (le 19/12 — remplacée par la v17, GO explicite)
Lot : BatteriePage.qml SEUL (BattMon.qml inchangé v15, BatterieTile.qml
inchangé v12). Changements : balancement de la voiture retiré (rotAngle/
Rotation/Behavior/carAnim + Connections reset supprimés), image voiture
élargie 208×124 → 280×166 (ratio quasi exact du PNG 560×333, rendu plus net),
logo € déplacé en haut à droite du tambour (x 204, y 36), molettes à leur
position d'origine (24/92/150), halo 288 px, badge (210,138) et câble
(ax 71/ay 58, ctrl 18/48, bx 14/by 30) recalés.
Préparation : stage_v16/HomeScreen/BatteriePage.qml (md5 69fbc49b…, LF),
test_v16.sh + inject_v16.sh créés. Visuels : apercu_page_v40.png,
zoom_costbox_v40.png, apercu_costbox_anim_v40.gif (mock v40 = rendu QML).
Dépôt GitHub baptjenny-stack/ioniq5-tuile-batterie mis à jour AVANT
l'injection (commit fec38b8 : qml v16 + visuel/ + tarball v16 + README ;
commit 43ee32a : .gitattributes eol=lf). Le commit web de l'utilisateur
(a64d3c8 « Add files via upload » : apercu_page_v36.png + tarball v15)
réintégré par rebase sans force push, tarball v15 retiré.
Test offscreen AVANT injection (test_v16.sh, zone /tmp/test_v16) : 0 erreur
propre, seulement le bruit usine (HMIEVENTS/AppHome_Enum/OpenGL). Premier
essai interrompu : voiture hors ligne (box et hotspot timeout) → boucle de
surveillance cron 2 min mise en place, puis GO utilisateur, voiture revenue.
Pincette : stage_v16 recréé avec l'arborescence HomeScreen/ (le 1er staging
était à plat → tar « Cannot stat », corrigé avant le test).
GO utilisateur → injection (inject_v16.sh) → backup BatteriePage.avant-v16
= 422671c2 (la v15) → push → md5 distant = local du 1er coup (69fbc49b) →
kill -15 → UI relancée → capture_v16_home.png : page vivante, PAS d'écran
noir, tuile « Batterie » 14 °C / 0 kW affichée. /tmp voiture nettoyé
(test_v16, logs, capture).

## Production à l'époque de la v16 (remplacée par la v17, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 69fbc49b3a12ff38eff7a24ed32232d3 (v16)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 1dca85b91d191e2f787cf1f582100fde (INCHANGÉ v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)
- Backups /rw_data/wifi/backup/ : BatteriePage.avant-v16 (= v15 422671c2)
  + tous les .avant-v13/.avant-v14/.avant-v15/.avant-install précédents.

## INJECTION v15 (À L'ÉPOQUE de la v15 — remplacée par la v16, le 19/12)
Test offscreen AVANT injection (test_v15.sh, zone /tmp/test_v15) : 0 erreur
propre, seulement le bruit usine (HMIEVENTS/AppHome_Enum/OpenGL). Constat :
le daemon de la voiture NE SERT PAS /model (réponse vide) → l'ETA preheat v15
tourne sur le repli pente locale (10 min de tempHist, affiché avec « ≈ »).
GO utilisateur → injection (inject_v15.sh) → md5 distants = locaux du 1er coup
→ kill -15 → UI relancée (PID 11317) → capture_v15_home.png : page vivante,
PAS d'écran noir, pastille « arrêté » grise visible.

## Contenu v15 (lot v14+v15, 2 fichiers)
1. BattMon.qml — v14 estimés AC temps réel : estMinAcTime() = durée initiale
   ((cible − sessStartSoc) × acMinPerPct) moins le temps écoulé depuis
   sessStartMs ; recalculé à chaque tick 2 s, décompte fluide sans attendre
   les paliers de SOC. Repli formule SOC v13 si début de session inconnu.
   DC intact (pente + taper).
2. BatteriePage.qml — v14 : heure de fin estimée AC dans la ligne de statut
   de la box session (« en charge AC · fin ≈ 22 h 30 ») + dépendance tick sur
   les estimés 80/100.
3. BatteriePage.qml — v15 : ETA consigne preheat 21 °C en haut au CENTRE de
   la ligne de titre du graphe T° (« consigne 21 °C dans ≈ 18 min »), ambre,
   affiché SEULEMENT si preheat effectivement actif (preparing/active).
   Source : /model du daemon (eta_21c_s, comme la page battery SCOURGE) ;
   /model absent sur notre daemon → repli pente locale active.
   Rafraîchi chaque seconde via etaTick + à chaque réponse /model.

## Fichiers en production (md5 vérifiés après push ET après redémarrage UI, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 422671c2ce4a49064b31a8ffea3bc216 (v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = 1dca85b91d191e2f787cf1f582100fde (v15)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)

## INJECTION v13 (le 19/12, validée par le verrou anti-écran-noir)
Test offscreen AVANT injection (test_v13.sh, zone /tmp/test_v13) : logs de
6 lignes chacun — seulement le bruit attendu (HMIEVENTS/AppHome_Enum non
installés en qmlscene + warning OpenGL), identique à la référence production.
Aucune erreur propre. Puis GO utilisateur → injection (inject_v13.sh) →
md5 distants = locaux du 1er coup → kill -15 PID 12604 → UI relancée →
capture capture_v13_home.png : page vivante, PAS d'écran noir, et la
machine d'états preheat déjà en action à l'écran (pastille « demandée »
ambre + bouton « Stop preheat » pendant la demande).

## Contenu v13 (3 modifs, 2 fichiers)
1. BattMon.qml — estimation AC exacte : acMinPerPct = capacityKwh×60 /
   (acFixedKw×100) = 16,1 min/% (72,5 kWh / 2,7 kW). estMinTo()/estMinTo100()
   en AC = (cible − socPct) × acMinPerPct, exact dès le premier tick.
   DC inchangé (pente + taper).
2. BatteriePage.qml — vague verte retirée : carFillCv ne dessine plus que
   carSrc (l'image voiture). Supprimé fillFrac/wavePh/Timer 50 ms/remplissage
   translucide/surface ondulée. Conservés : halo, badge éclair (glowK),
   pulses câble (pulseA/pulseB), balancement ±22° (carAnim).
3. BatteriePage.qml — pastille preheat = machine d'états complète SCOURGE
   (heaterText/heaterChipTone, traduite) : arrêté gris / envoi…, demandée,
   démarrage, préparation, arrêt…, non confirmé, arrêt non confirmé (ambre) /
   actif (vert) / service indisponible (rouge). TOUJOURS visible (plus de
   clause visible:), largeur 150→230, ordre des tests identique à SCOURGE.
   Aperçu des 10 états : apercu_chip_etats_v32.png.

## Fichiers en production (md5 vérifiés après push ET après redémarrage UI, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = 0a99d47de40fb7f476637d3767b2cf79 (v13)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = cf7bf215619d202479ed3b236f8f5899 (v13)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (INCHANGÉ v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)

## INJECTION v12 (le 19/12, validée par le verrou anti-écran-noir)
Test offscreen AVANT injection (test_v12.sh, zone /tmp/test_v12) : logs de
6 lignes chacun — seulement le bruit attendu (HMIEVENTS/AppHome_Enum non
installés en qmlscene + warning OpenGL). Aucune erreur propre. Puis GO
utilisateur → injection (inject_v12.sh) → md5 distants = locaux du 1er coup
→ kill -15 PID 12818 → UI relancée → captures ecran_v12_injection.png /
ecran_v12_home.png : page vivante, PAS d'écran noir.

## Contenu v12 (8 lots, tous validés par l'utilisateur via aperçus)
1. Animation voiture conforme apercu_costbox_anim.gif (translucide, ondulée,
   halo, badge, pulses — voir détail v11 ci-dessous).
2. Charge AC fixée à 2.7 kW (BattMon : acFixedKw=2.7, kwShown AC permanent ;
   DC inchangé) ; sessKwh intègre 2.7×t dès le début.
3. Box session : colonne « Puissance moyenne » (sessKwh/temps écoulé, figée
   après la fin) ; estimés 80/100 déplacés ; case centrale bas vide (accepté).
4. Flèches-boutons ± des molettes (pilules 36×22, chevron Canvas, ±1 modulo 10,
   glisser conservé).
5. Point décimal « 0.59 » : disque Rectangle 8×8 centré (82,139) dans costBox.
6. Graphe température TOUJOURS actif, 2 h glissantes horodatées (BattMon :
   tempHist+tempHistT, pushTemp permanent 4 s/30 s, purge 2 h, survit aux
   sessions ; clearTemp au Kill log seulement) ; axe X horodaté à âges absolus
   (fmtAgeMin : « maintenant », « -45 min », « -1 h 30 ») ; pan indépendant
   (panTempBy/tempFollowLive) ; titre « · 2 h ». Puissance inchangée (40 min).
7. Bandeau : chip état preheat (actif vert / starting ambre, cache sinon) à
   droite du bouton preheat (démon 127.0.0.1:8088) ; Open port centré page.
8. Tuile BatterieTile.qml : label « Batterie » SOUS le carré — copie exacte
   du label SCOURGE (QText, ConstantModel.FONT_SIZE_39, sans couleur,
   centre y=188). Valeurs T° (couleur thermique tempColor) + kW (dégradé
   12 bandes sur la boîte de ligne) inchangées.

## Fichiers en production À L'ÉPOQUE de la v13 (md5 vérifiés après push, le 19/12)
- /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/BatteriePage.qml = ceac5132cb5c1abab36f4b905d921042 (v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/BattMon.qml = c10c5d3db09f363c7ccdacc6df3e998b (v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/BatterieTile.qml = 8d264b8089bd0b37b2dbf32ade7bb6d9 (v12)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/qmldir = afcc645a237caf5734e532c5d78df587 (INCHANGÉ)
- /app/share/AppHomeScreen/qml_eco3.0/component/battmon/ioniq5_model_small.png = 0cb1cc231db4060e38655860276e299b (INCHANGÉ)

## Backups dans /rw_data/wifi/backup/ (md5 vérifiés avant push)
- BatteriePage.avant-v15 = 0a99d47de40fb7f476637d3767b2cf79 (= v13)
- BattMon.avant-v15 = cf7bf215619d202479ed3b236f8f5899 (= v13)
- BatteriePage.avant-v13 = ceac5132cb5c1abab36f4b905d921042 (= v12)
- BattMon.avant-v13 = c10c5d3db09f363c7ccdacc6df3e998b (= v12)
- BatteriePage.avant-v12 = 25dbc92a96d504f8974b744f78f3b352 (= v11)
- BattMon.avant-v12 = 6b71af3097247d68a42fe62353be7e61 (= v11)
- BatterieTile.avant-v12 = b1a456fc18c2062928ae80db33a8f471 (= v10)

## Backups historiques
- BatteriePage.avant-v11 = ad36edc0825e9ba78c801eddd219104e (= v10)
- BattMon.avant-v11 = b89c9dd4009f5c288b3d96c3a66a8630 (= v10)

- Plus anciens : *.avant-v10 = état v9 ; *.avant-battmon = page historique volatile.

## Contenu v11 (ce qui change par rapport à v10)
1. Bande d'actions inversée par symétrie centrale : Home (ex-Exit) à gauche ·
   Kill log · Start preheat (bouton battery SCOURGE, repris tel quel) ·
   Open port (NOUVEAU, style battery SCOURGE, ouvre/ferme la trappe de charge).
   Motif : bouton système à gauche (volant/conducteur à gauche).
2. Box « session de charge » 200 px au-dessus de la box coût.
3. Box coût 286 px : titre « Coût de la recharge » ; « Coût estimé » + valeur
   (ex. 2.77 €) en HAUT À DROITE ; molettes tambour vertical agrandies 116→150 px
   (euros · dixièmes · centièmes) ; logo € et point centrés sur y=139 ;
   label « prix du kW · glisser molettes » SOUS les molettes (y=246).
   Chevrons < > testés puis SUPPRIMÉS (décision utilisateur) ; le glisser suit
   le doigt (haut = +1).
4. Voiture 3D animée (ioniq5_model_small.png) dans la box : balancement ±1.2°
   (rotation sur l'axe Y), halo pulsant, câble + pulses, remplissage vert par
   phase, badge éclair (fondu de vert).
5. BattMon v11 : sessKwh, lastSessKwh, lastSessMin, estMinTo(80/100) (pente
   socHist) — alimentent la box session et le coût estimé.

## Tuile BatterieTile.qml — DÉCISION FINALE
Restée EXACTEMENT comme avant toutes les modifs du jour (md5 b1a456fc...,
version v10). Toutes les propositions (label dans le carré, style SCOURGE
complet, label sous le carré, icône « Tweaks », renommage « Batterie ») ont été
REFUSÉES. Ne pas redéployer BatterieTile.qml ni retoucher la tuile sans demande
explicite de l'utilisateur.

## Correctif attrapé par le test anti-écran-noir (IMPORTANT)
4× `loops: Infinite` → `loops: Animation.Infinite` (BatteriePage.qml, lignes
1179/1231/1272/1370). `Infinite` seul est une erreur QML qui aurait cassé la
page dans l'app. Toute nouvelle animation sur la voiture DOIT passer le test
qmlscene offscreen avant injection.

## Méthode de vérification anti-écran-noir (reproductible)
1. Zone de test sur la voiture : /tmp/test_v11 = symlinks vers le système
   (imports/, composants) + les NOUVEAUX fichiers + stubs QML des modules
   internes (HMIEVENTS, AppHome_Enum dans /tmp/test_v11/imports/ — propriétés
   en minuscule, jamais évaluées au chargement).
2. qmlscene offscreen de BatteriePage.qml dans cette zone.
3. Critère : 0 erreur propre à nos fichiers. Le bruit context properties usine
   (defineModel, HomeThemeHelper, ConstantModel, AppHomeModel, DEVICE_HEIGHT,
   QML_Handler) est identique en v10 qui tourne — ignorable.
4. Vérifs statiques : imports identiques à la prod, pas de QtGraphicalEffects,
   pas de ctx.ellipse, équilibres {} () OK, pas d'ids/propriétés/fonctions
   dupliqués.

## Injection v11 (retour d'expérience)
- Test offscreen AVANT injection (voir méthode ci-dessus) → attrapé le bug
  Animation.Infinite → corrigé → GO utilisateur → injection.
- UN SEUL flux : tar czf local des fichiers (staging LF dans
  tile_batterie/stage_v11/) | ssh « tar xzf - -C qml_eco3.0 && chmod 644 &&
  sync && remount ro && md5sum ». md5 locaux = md5 distants du 1er coup.
- qmlscene production BatteriePage.qml : AUCUNE erreur QML (bruit HMIEVENTS/
  AppHome_Enum/OpenGL filtré).
- kill -15 PID 3615 → relancé par le lanceur (nouveau PID 28884). JAMAIS killall.
- Capture /tmp/wayland-screenshot.png → ecran_v11_injection.png : écran
  d'accueil vivant, PAS d'écran noir. Utilisateur : « ok, ça fonctionne ».
- /tmp/test_v11 nettoyé après validation.

## Durées de vie de l'historique (inchangé v10)
- En charge : anneau 600 pts à 4 s = 40 min glissantes.
- Fin de charge : consultation ~90 s (3 ticks à 30 s), puis vidage auto.
- Kill log : effacement immédiat + retour Direct. Reboot : tout perdu (RAM).
- Projet persistance disque « historik survivor » : NON construit
  (voir IDEA_historik_survivor.md).

## Divers
- Daemon : /rw_data/battery/battery_daemon (HTTP 127.0.0.1:8088 /status) — intact.
- SSH maison : ssh -p 2222 car@192.168.1.228 (BatchMode, UserKnownHostsFile kh
  du scratchpad). Hotspot : car@10.10.0.1. Backup password : car/electric.
  Connexion lente après boot → TOUT faire en un seul tar/ssh.
- Capture (méthode validée 20/12) : le client `/usr/libexec/weston-screenshooter`
  IGNORE ses arguments et écrit `wayland-screenshot.png` dans le CWD du ssh ;
  tirer puis `ssh "cat /rw_data/wifi/home/wayland-screenshot.png" > local.png`,
  supprimer à bord. Piège : RC=0 sans écriture pendant un (re)start d'
  AppHomeScreen (churn IVI) — vérifier l'existence du fichier et retenter.
- Aperçus locaux : apercu_page_vN.png (aperçus PIL d'iter). OBSOLÈTES :
  apercu_tuile_v11.png, batterie_icon_d/n.png (jamais déployés).
- Local vs production : BattMon.qml, qmldir, ioniq5_model_small.png,
  BatterieTile.qml = identiques à la production. BatteriePage.qml local = déjà
  corrige animation (voir EN ATTENTE D'INJECTION en tete), production = v11.

---

## ÉTAT FINAL V1.2 (20/12) — v31 → v35 : rejeu complet + T° extérieure + SOC session

### v31 / v31.2 — rejeu des sessions DC (validé terrain)
- Daemon v3 (2026-12-20.3) : `/sessions` + `/history` enrichis (energy_kwh trapézoïdal,
  avg_kw, soc_start/soc_end, kw_max, duration_s). Pièges : push `cat >` → chmod 755 ;
  `cp` sur binaire actif = « Text file busy » → `mv` ; pas de curl à bord → tests via tunnel
  SSH `ssh -L 18088:127.0.0.1:8088`.
- QML : bouton Rejouer + menu 10 sessions (rotation daemon, tri lexicographique),
  courbes grisées sur les 3 graphes, box session + coût rejoués, auto-exit si charge réelle.
- v31.1 : chip « Historique » rendu non-cliquable (bouton trappe dessous) ; doorButton masqué en rejeu.
- v31.2 : coût du rejeu FIGÉ au prix d'époque — daemon v4 (2026-12-20.4) : endpoint
  `GET /price?v=X.XX` (debounce 400 ms), persistance `/voicememo/battmon/price.txt`,
  prix dans l'en-tête des nouveaux CSV (`price_eur_kwh=`), `/sessions` + `/history`
  renvoient le prix (-1 = session ancienne) ; QML `replayPrice` figé.
- v31.3 (fenêtre défilante) : mécanique live réutilisée (backOffset, 600 s visibles),
  clipping canvas, chips « → glisser : session » / « ● fin », tap = retour fin de session ;
  graphe T° reste pleine session (pan sans objet).
- v31.4 (reconstruction coupures) : les coupures de contact pendant une charge DC créent des
  trous dans le CSV (voiture endormie, reprise via session.state). QML : `strokeReplayPath`
  ponte les trous > 180 s en pointillé gris #A9B2BA (interpolation), légende
  « ─ ─ reconstruction » si un trou est visible dans la fenêtre.
- Session fictive v2 (9 → 85 %, 40 min, coupure 10 min au milieu t=900→1500, courbe
  réaliste Ioniq 5 : rampe 88→120 kW, plateau, taper quadratique 120→90 kW, énergie
  56.80 kWh cohérente avec 76 % × 0.7474 kWh/%) : `session_20261220_141530.csv`,
  générateur faux_session (rendement 0.97, pas 30 s). Ancienne session 063210 supprimée.
- Daemon v5 (2026-12-20.5) : trous > 180 s = 0 kWh (l'intégration linéaire faussait l'énergie).
- VALIDATION TERRAIN : rejeu de la session fictive conforme (« ça a l'air OK »).

### v35 — V1.2 : T° extérieure + SOC session (20/12)
- **Fix « rejeu sans courbes »** : `ctx.setLineDash` n'existe pas dans le Canvas Qt 5.4.1
  embarqué → TypeError → les 3 canvases avortaient après la grille. Réécrit avec tirets
  manuels (helper `dashSeg`, 5/4 px). Leçon : diff d'API Qt à chaque évolution QML.
- **T° extérieure** — source VALIDÉE : `appClimateModel.ambienTemp` = température EXTÉRIEURE
  (SPEC hkg_SCOURGE : « exterior temperature | appClimateModel.ambienTemp ; echoed to
  POST /env every 10 s » ; propriété `outsideTemp` dans leur Page.qml). La température
  d'habitacle (non récupérable côté SCOURGE) n'est PAS utilisée. Guard identique à SCOURGE
  (undefined/null/"") + bornage -50..60 °C, fallback « T° ext : -- » gris.
- **Daemon v6 (2026-12-20.6)** md5 binaire e1b37f57 : CSV sessions 5 champs
  (`fields=t_rel_s,soc_pct,kw_dc,batt_min_c,out_temp_c`), `POST /env?ambient_c=`
  stocké frais 30 s, `/status` + ambient_c/ambient_valid, `/history` échantillons 5-wide
  (out_temp -1.0 pour les anciens CSV 4 champs — rétrocompat testée), filtre /history
  élargi (linelen<160). Tests WSL vcan0 + cansend maison + poll /env simulé : OK complet.
- **QML** : Timer envPoll 10 s (running: page visible, triggeredOnStart) → POST /env ;
  tuile T° : « T° ext : x °C » à droite de la valeur (15 px, `tempColor()`, marge 14) ;
  menu Rejouer : « 09 % → 85 % » centré entre date et durée (masqué pour la session
  active) ; box session : label « SOC » + « 09 → 85 % » dans le creux du bas (rejeu),
  « -- » sinon. Helper `fmtSocRange` (padded, → U+2192).
- **CSV final embarqué** : session_20261220_141530.csv md5 80b099f2 (62 échantillons,
  out_temp 7.9→8.3 °C, cohérent avec les 8 °C du cluster).
- Déploiements : daemon v6 + QML 789d7c4c (v6) puis QML a8674a0a (v35). Backups :
  battery_daemon.avant-v6-20261220, BatteriePage.avant-v6/v35-20261220.qml,
  session_20261220_141530.avant-outtemp.csv.
- VALIDATION À L'ÉCRAN (captures 09:19/09:41/09:49) : « T° ext : 8 °C » dans la tuile,
  slot « SOC » dans la box, preheat actif avec ETA « consigne 21 °C dans 30 min ».

## ÉTAT FINAL V1.2.1 (20/12 soir) — préparation (avant GO, voiture hors ligne)

- Voiture passée en mode AP puis hors ligne : AUCUNE injection à ce stade ; tout est
  préparé et testé statiquement côté scratchpad, versement GitHub de l'état.
  GO obtenu plus tard dans la soirée → injections réalisées, voir la section
  « Injection terrain V1.2.1 » ci-dessous.
- **v36 (QML, filtres rejeu)** : T° et kW négatifs exclus du rejeu (`tv < 0` échelle/tracé/points,
  `rrs[ri][2] < 0` kW ; kw=0 reste valide = fin de charge). Plongées du rejeu corrigées.
  Inclus dans le candidat v37. (Était md5 2e0d4c65 avant v37.)
- **v37 (QML, hint swipe)** : « → glisser : historique » masqué tant que le pan n'a pas de
  recul (tempHist > 150 pts ; puissance : kwHist > 150 en live, replaySamples > fenêtre en rejeu).
  Constat terrain (capture visuel/capture_temps_reel_1031.jpg) : swipe inerte en temps réel
  après ~14 min à l'arrêt — NORMAL : recul max = points collectés − 150 ; 150 pts = 10 min de
  charge (4 s) ou 75 min à l'arrêt (30 s), rétention 2 h.
- Candidat versé : `qml/HomeScreen/BatteriePage.qml.candidat-v37` (v35 + v36 + v37, md5 1f49ee22,
  check statique OK). Déploiement prévu avec backup BatteriePage.avant-v36-20261220 (a8674a0a).
- **Icônes wifi / bluetooth (icone-dc-ui)** : chevauchement constaté (bluetooth téléphone activé,
  marge fixe 114 mesurée BT éteint le 19/12). Candidat `main.qml.candidat-icons` (md5 783828f5) :
  mesure toutes les 3 s du bord gauche du groupe natif visible dans la barre (loader_4) et ancrage
  7 px avant, repli 114 si mesure impossible ; label DC suit. Détail et photo dans le README
  icone-dc-ui. Lecture seule du QML de barre native (STComponent) à faire à la reconnexion.
- **Calcul coût v8 (préparation, python, miroir ses_scan_line)** : session réelle 090852 =
  5,15 kWh loggés + 7,52 kWh compensés (dSOC×72,5, clamp 240 kW sur la durée horodatée, overlap
  -0,454) = 12,67 kWh → 4,33 € @ 0,342 €/kWh vs borne 14,4 kWh / 4,93 € (−12 %). Fuseau corrigé
  (log UTC → 10:08:52 réelles). Daemon v8 en cours (JSON builders restants), non versé ici.

## Injection terrain V1.2.1 (20/12 soir, GO obtenu)

GO explicite du user (« Go de la tour de controle!! ») → injections à bord,
toutes avec backup + md5 vérifié.

- **Daemon v8** : compilé WSL (`gcc -O2 -Wall -Wextra -static`, 4 warnings
  unused-result préexistants), md5 `476fb23d` → `/rw_data/battery/battery_daemon`
  (backup `battery_daemon.avant-v8-20261220` = `e1b37f57`, v6). Piège
  « Text file busy » : `systemctl stop` avant `cp`, `start` après. Service
  active, PID 30143. Contenu : builders JSON /sessions et /history avec
  `gap_est_kwh` + `energy_total_kwh` (avg_kw sur le total), version
  « 2026-12-20.8 », correctif critique `sc.last_soc = -1` dans l'init du scan
  /history (sinon SOC 0 % fictif → compensation fantôme clampée à +2.00 kWh),
  clamp 240 kW, fuseau CET.
- **Tests** : test_v8.sh 12/12 OK (replica 090852 patché = 5.15/7.52/12.67 ;
  SOC figé → gap 0.00, total 2.70 ; clamp 240 kW → 16.00) ; régression
  test_v7.sh OK.
- **CSV session 090852** : `/voicememo/battmon/sessions/session_20261220_090852.csv`
  patché (md5 `1a378bb7` ; backup `.avant-patch-v8-20261220` = `ee9c891b`,
  original). Pas de curl/wget à bord → tunnel SSH
  `ssh -f -N -L 18088:127.0.0.1:8088` puis curl 127.0.0.1:18088.
- **QML** : `BatteriePage.qml` v37 (md5 `1f49ee22`, backup
  `BatteriePage.avant-v37-20261220` = `a8674a0a`) et `main.qml` icônes v2
  (md5 `783828f5`, backup `main.qml.avant-icons-v2-20261220` = `1ebdbbfd`)
  posés à bord, md5 vérifiés.
- **Validations à bord** : `/history?file=session_20261220_090852.csv` =
  {energy_kwh 5.15, gap_est_kwh 7.52, energy_total_kwh 12.67, avg 81.6,
  soc 71→86.5} exactement conforme au calcul python ; session fictive 141530
  → gap 0 (pas de compensation fantôme).
- **Offscreen** (QT_QPA_PLATFORM=offscreen, args du live, cwd /app/bin) :
  remap qml→qml_eco3.0 confirmé, ZÉRO erreur QML, segfault final = bruit dbus
  attendu. `kill -15` → UI relancée (PID 10174), battery-daemon active.
- **weston-screenshooter HS** : RC=0 mais aucun fichier (toutes variantes
  HDMI-A-1/DP-1/relatif/WAYLAND_DISPLAY) — écran probablement en veille.
- **Reste à vérifier visuellement à bord** : barre de statut avec bluetooth
  actif (icône AP décalée à gauche du groupe natif) ; rejeu 090852 = plateau
  122 + pont pointillé 150→469 ; hint « glisser » absent sous le seuil de
  150 pts ; box coût via energy_total (~4.94 € affichés car prix en-tête 0.39
  non corrigé — correction 0.39→0.34 proposée, jamais validée).
