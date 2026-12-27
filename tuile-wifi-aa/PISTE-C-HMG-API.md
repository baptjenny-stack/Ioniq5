# PISTE C — HMG-API : graine pour le fork (28/12)

## Découvertes web (27/12)

1. **addioCable-HyundaiCarplay** (LocalPaperAI, par Adrixop95, maintenu) :
   - CarPlay sans fil Gen5W_L (Ioniq 5/6, EV6) — paquets USB prêts à installer
   - Fix du mur n°1 : masquer/stopper `supplicantmanager.service` et
     `supplicantmanager.path` avant de charger le WiFi (script `oem_wifi_stop`)
     → plus de conflit avec le peer D-Bus de connmand → WiFi up 3-5 s plus tôt
   - PR #85 (boot timing), PR #94 (hotspot), release v1.2.61
   - Support Android Auto en rodage (issue #42 : problèmes connexion AA)
   - Chip WiFi = Broadcom BCM4359 (bcmdhd), reconstruction des IE/beacon OEM

2. **Open-HMG/hmgapi-wireless-cp-aa** : CarPlay + Android Auto SANS FIL pour
   Gen5W, turn-by-turn sur cluster ET HUD, via l'hotspot de la voiture.

3. **Open-HMG/HMG-API** (le framework) : gestionnaire de mods Gen5W.
   - Chaque mod = interrupteur + réglages + log, SANS patcher les apps origine
   - Successeur de HMG Leafia Plus (archivé)
   - Firmwares testés : 260507, 260903 (+ NEMESIS 1.16.9/1.17.1)
   - **NOTRE FIRMWARE 260128 = PLUS ANCIEN, NON TESTÉ OFFICIELLEMENT** = risque n°1
   - Forks existants : VysseCodes/HMG-API, sirishant, MichaelDudgeon (projection-tbt)
   - Docs clés : HMG-API/README.md ;
     projection-ev-routing/docs/HMG-API-COMPARISON.md (LEUR doc comparative — à lire en premier)
   - Reddit : r/Ioniq5 « A list of NEMESIS community packages »

4. **Open-HMG/projection-tbt** : turn-by-turn AA/CarPlay sur cluster+HUD.
   - **INCLUT le navprio** (notre fonction GPS/AA priorité = leur domaine)
   - Patch mémoire de la lib Android Auto (même famille que notre ndg_inject)
   - « update Wireless CarPlay/AA to v3.0 to avoid conflicts »
   - Variantes : projection-tbt-transfer (désinstallation ?)

5. **Open-HMG/projection-ev-routing** : leur version de notre « AA automotive »
   (energie + données véhicule dans Google Maps : charging stops, battery on
   arrival) — le projet dont on avait pris le ev-model.

## Liens avec notre travail

- Notre TBT (ndg_inject de JaredReabow) ≈ leur projection-tbt (même approche
  mémoire, framework maintenu chez eux : interrupteurs/logs)
- Notre navprio maison (aa-navfocus) ≈ leur navprio inclus dans projection-tbt
- Notre « AA automotive » dormant (ev-model) ≈ leur projection-ev-routing

## Plan suggéré pour le fork

1. Lire projection-ev-routing/docs/HMG-API-COMPARISON.md (leur analyse comparative)
2. Vérifier compat firmware 260128 (issues + forks + Car Report)
3. Évaluer projection-tbt en remplacement de notre TBT ndg (navprio inclus)
4. Plan de migration : désinstallation PROPRE de notre chaîne ndg
   (conflits = danger : ndg_inject + AppProjection + canrx + TBT guard)
5. Éventuellement : tester addioCable USB en parallèle (CarPlay d'abord)

## Contexte bord (27/12 fin de journée)

- État : classique pur restauré — boot AP+AA+TBT (marqueur boot_aa présent,
  mode=carplay sauvé, canal 36), tuile v8.1 (294c681c, rangée AU DÉMARRAGE
  retirée), TBT v7.2 armée, navprio actif (AA_NAV_FOCUS=0)
- La fonction prio AP/client = structurellement impossible (3 murs : boot
  grace supplicant OEM, anti-flood box, filet interne daemon) — le v7.3
  (ping passerelle) fonctionne mais ne règle pas la guerre interne du daemon
- GitHub : commit 3aaffdc (v8 + TBT v7.2 + JOURNAL-20261227)
- Le client au bouton = fiable (mais anti-flood box = éviter les bascules
  rapides répétées : attendre ~1 min entre les bascules)
