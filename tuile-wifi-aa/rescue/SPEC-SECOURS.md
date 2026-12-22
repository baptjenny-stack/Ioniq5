# SPEC — Terminal de secours local (onglet « Secours », tuile WiFi)

Idée d'origine : user (2026-12-21). Objectif : piloter la voiture en root depuis son propre écran,
sans aucune liaison réseau (wifi client mort, AP mort, 4G morte, Bluetooth mort).
Principe : l'écran de l'autoradio est le canal le plus fiable — le dernier à mourir.

## 1. Architecture

- Tuile QML (onglet Secours) → HTTP vers **127.0.0.1:8094** → écouteur → exécution locale (root) → sortie texte.
- Même pattern que l'existant : 8090 (wifi-daemon), 8092 (aa-btn). Port 8094 : 8093 était déjà pris par le service ap-config (découverte au codage).
- Écouteur : **busybox httpd** (présent sur la voiture) en CGI, zéro dépendance nouvelle :
  `busybox httpd -f -p 127.0.0.1:8094 -h /rw_data/wifi/rescue/www`
  Un seul script CGI (`/cgi-bin/rescue`, shell) qui lit le POST, exécute, répond en texte.
- Loopback accepté par le firewall durci (vérifié : `-A INPUT -i lo -j ACCEPT` en place).

## 2. Endpoints du CGI

| Endpoint | Action | Sortie |
|---|---|---|
| `GET ?op=status` | état : écouteur, nb backups, client wifi, iptables + **adresses : client_ssid/client_ip/client_rssi, ap_ssid/ap_ip, ssh_port, dernier verdict** | JSON 1 ligne |
| `GET ?op=history` | 10 dernières commandes (source rescue.log) | JSON |
| `POST op=preset&name=X` | exécute le préréglage X (§3) | texte horodaté |
| `POST op=exec&cmd=...` | commande libre `sh -c`, timeout 10 s, sortie plafonnée ~8 Ko | texte horodaté |

- Chaque appel est journalisé dans `/rw_data/wifi/rescue.log` (horodatage, op, sortie tronquée).
- L'historique de la console = les dernières lignes de rescue.log, rechargées à l'ouverture de l'onglet.

**Verdict explicite en fin d'action (accord user, §3) :**
- Toute action de RÉPARATION se termine par une ligne standard :
  `OK · <action> — <raison courte>` (vert #9FD6A4) ou
  `ÉCHEC · <action> — <raison>` (rouge). Un ÉCHEC porte toujours sa raison.
- Le verdict est CALCULÉ : chaque préréglage embarque son test de succès réel, pas le simple code
  retour — Wi-Fi reset : IP obtenue en 20 s · AP ON : interface levée + udhcpd actif ·
  Hotfix : règle ESTABLISHED,RELATED présente · Unités : 2 md5 conformes + unités actives ·
  Restaurations : fichiers identiques au snapshot (md5) · Snapshot : répertoire + 4 fichiers.
- Les actions d'INFORMATION (État réseau, Ping test, Logs secours) reçoivent un RÉSUMÉ
  (ex. `3/3 ping OK · IP 192.168.1.228 · -66 dBm`) — pas de verdict OK/ÉCHEC.
- La carte statut affiche « Dernière action : OK (il y a N min) » ou « ÉCHEC — voir console ».
- Les verdicts sont des lignes console normales : historique persistant, incluses dans Logs secours.
- **« En cours » + STOP (accord user, §4 de la liste)** :
  - Dès l'appui : bouton source en état « en cours… », ligne grise ouverte en console
    (« … <action> en cours »), et VERROUILLAGE de tous les autres boutons + Exécuter
    (impossible de relancer en double — le piège de l'utilisateur qui doute et re-clique).
  - Le bouton Exécuter SE TRANSFORME en STOP rouge tant qu'une action tourne.
  - Moteur : PID de l'action en cours noté par le CGI → STOP envoie SIGTERM
    (SIGKILL après 3 s si nécessaire). Timeout 10 s déjà en place en filet.
  - Sécurité : les scripts d'action nettoyent derrière eux — interruption en pleine
    action → remount ro de / par le handler de nettoyage, jamais de système en écriture.
  - Après STOP : ligne « INTERROMPU · <action> — photo auto conservée » (le point 2
    garantit que l'état d'avant reste récupérable).
  - V1 : indicateur + verrouillage + verdict final. Lignes intermédiaires (ex. « unité 1/2 »)
    en option v1.5 via poll du log — à trancher en codant.

## 3. Préréglages — 16 boutons, 2 colonnes (agencement user, croquis v3 du 21/12)

Titre de la box : « Préréglages (réparer sans clavier) ». Cyan = direct ; orange/rouge = double-appui « Confirmer ? ».
Chaque préréglage = une séquence de commandes validée cette semaine (rien d'improvisé).

| # | Bouton | Couleur | Séquence |
|---|---|---|---|
| 1 | Wi-Fi reset | cyan | POST 8090 `/client/disconnect` puis `/client/connect` (endpoints daemon existants) |
| 2 | Wi-Fi ON | cyan | activation wlan + client via daemon/scripts existants |
| 3 | Wi-Fi OFF | cyan | arrêt propre wlan |
| 4 | AP ON | cyan | démarrage AP (ap-up.sh) — rouvre le chemin de secours n°2 (SSH via AP) |
| 5 | AP OFF | cyan | arrêt propre AP (ap-down.sh) |
| 6 | SSH relance | cyan | relance du service SSH/port 2222 (mécanisme existant /rw_data/wifi/ssh) |
| 7 | Client HUAWEI | cyan | restauration config connue-bonne (`config.conf.bak-ssid-20261221` + wpa si applicable) puis reconnexion (1) |
| 8 | État réseau | cyan | dump inline console : ip addr, iw dev, routes, état wpa |
| 9 | Ping test | cyan | ping passerelle + 1.1.1.1 + DNS, résultat en console |
| 10 | Logs secours | cyan | bundle tar.gz dans /rw_data/wifi/ : dmesg, journalctl tail, ip, iw, ps, logs |
| 11 | Snapshot cfg | cyan | copie datée de config.conf, wpa_supplicant.conf, ap.conf → /rw_data/wifi/snap-<ts>/ |
| 12 | Restaurer snap | orange | restauration du dernier snapshot (configs wifi client + AP) |
| 13 | AP → défaut | orange | restauration SSID/PSK Ioniq5Kme depuis `ap.conf.bak-ssid-20261221` (remède incident SSID 6h-9h) |
| 14 | Unités → origine | orange | remount rw / → tar units-orig.tar.gz → iptables-manager (md5 98ea9ddc…) + mediamanager (md5 b792a4186b625beec41cf67a9630eb35) → md5 check → remount ro → daemon-reload → restart |
| 15 | Hotfix iptables | orange | `iptables-restore --noflush` des 3 fichiers chargés par /etc/init.d/iptables-manager.sh (20_harden, 30_wl_static, 50_log — chemins figés depuis le script) |
| 16 | Reboot UI | rouge | `systemctl reboot` |

Séquences exactes : la moitié est figée (endpoints QML lus, §9) ; le reste à figer en lisant
les scripts de la voiture (lecture seule, présentées au user avant injection).
Les séquences pourront bouger en cours de développement (accord user).

**Snapshot automatique avant action orange/rouge (accord user, §« photographier avant de réparer ») :**
- Déclenché silencieusement par le CGI AVANT tout préréglage orange/rouge modifiant des fichiers
  (Restaurer snap, AP → défaut, Unités → origine, Hotfix iptables).
- Contenu : les 4 configs réseau (config.conf, wpa_supplicant.conf, ap.conf, udhcpd.conf) ;
  + les 2 unités systemd si « Unités → origine » ; + dump `iptables-save` si « Hotfix iptables ».
- Emplacement : `/rw_data/wifi/snap-auto-<AAAAMMJJ-HHMMSS>/` — séparé des snapshots manuels (snap-*).
- Rotation : 5 dernières photos auto ; les manuels ne tournent jamais.
- UI : ligne verte en console avant l'action (« photo auto → snap-auto-…/ (N fichiers) ») ;
  ligne grise « photo auto avant action » dans le menu déroulant du bouton.
- « Restaurer snap » : sa photo auto capture l'état avant restauration (annuler une restauration = possible) ;
  son menu déroulant affiche le nom du snapshot qui sera restauré (le plus récent, auto ou manuel).
- Exception : « Reboot UI » ne prend pas de photo (ne modifie rien, la vitesse compte).

## 4. UI (6e onglet « Secours ») — agencement proposé par le user (croquis du 21/12)

Deux colonnes (visuel de référence : apercu-terminal-secours-v2.svg) :

- **Colonne gauche (~70 %)** :
  - Console (sorties horodatées, monospace) en haut
  - Barre de saisie (champ + Exécuter + Effacer) sous la console
  - **Clavier permanent** en bas — le composant existant de la tuile (SSID/PSK) affiché en fixe,
    plus besoin de l'appeler ; adaptation mineure prévue si le composant est couplé à un champ précis
- **Colonne droite (~30 %)** :
  - Carte « Secours » en haut : écouteur actif/inactif, loopback, nb de backups
  - Box « Préréglages (réparer sans clavier) » : **16 boutons en 2 colonnes × 8 rangées** (§3)
- **Menu déroulant par bouton (accord user, v5)** : un appui ouvre un panneau flottant avec
  la description du préréglage + sa séquence exacte (§3) + le bouton d'action
  (« Lancer » pour cyan, « Confirmer ? » pour orange/rouge). Sans action sous 3 s → replié,
  retour d'origine. Plus de bande d'explication permanente → console agrandie, boutons plus hauts.
  À trancher : les cyan passent-ils par le menu (lecture avant action) ou exécution directe ?
- **Rappel d'historique (accord user, v6)** : bouton ↻ sur le champ de saisie → panneau déroulant
  dans l'espace libre entre clavier et box préréglages (bande morte, rien n'est masqué).
  10 dernières commandes (préréglages en cyan, libres en gris), un appui sur une ligne = rappel
  dans le champ. Pas de timer 3 s sur ce panneau (lecture libre) ; repli sur ↻ ou après rappel.
  Source : rescue.log → historique persistant, survit aux reboots.
  Le panneau s'arrête AU-DESSUS de la barre Reconnexion (aucun chevauchement).
- **Console défilante (accord user, v7)** : Flickable, glisser au doigt dans les 50 dernières
  lignes. Collage auto en bas SAUF si l'utilisateur a remonté pour lire ; dans ce cas une puce
  « ↓ N nouvelles lignes » apparaît en bas de console — un appui = retour en bas.
  Les nouveaux résultats n'arrachent jamais une lecture en cours.
- **Barre Reconnexion (accord user, v7)** : fine bande dans la zone morte sous le clavier
  (entre la rangée « ?123 . espace ' » et la box préréglages), rafraîchie en continu via op=status.
  Après « AP ON », elle dit où rebrancher le PC.
  **Gestion du débordement (accord user)** : 2 lignes (Client en haut, AP + « ssh -p 2222 » en bas) ;
  élision intelligente — SSID tronqués avec « … », IP JAMAIS tronquées ;
  ordre de priorité du contenu : IP > état > dBm > SSID > port.
  Filet ultime : swipe horizontal par ligne si ça déborde encore, avec chevron « › »
  quand il y a du contenu caché (l'info vitale reste visible d'emblée en urgence).
  La carte statut reste dédiée écouteur/backups/dernier verdict ; les adresses vivent dans cette barre.
- Couleurs : cyan = sans risque ; orange/rouge = double-appui « Confirmer ? »
  **Validation 2 étapes = pattern existant vérifié dans le QML (rbConfirmTimer, lignes 639-642) :
  1er appui → « Confirmer ? » ; sans 2e appui sous 3 s → le bouton revient à son état d'origine.**
  (Accord user : même comportement que le bouton « Rollback Sbrigati ».)
- Historique console = dernières lignes de rescue.log, rechargées à l'ouverture
- **Clavier : composant existant de la tuile (SSID/PSK), affiché en permanent.**
  Exigence user : toutes les touches testées en simulation avant injection.

## 5. Sécurité / garde-fous

- Bind **127.0.0.1 uniquement** — injoignable depuis le wifi client ou l'AP (test post-déploiement depuis le PC).
- Pas d'auth : acceptable car accès physique à l'écran requis (noté comme choix assumé).
- Timeout 10 s par commande, sortie plafonnée, pas de session interactive (commandes one-shot, shell neuf).
- **Filet : photo automatique avant toute action orange/rouge modifiant des fichiers (§3)** —
  jamais réparer sans point de retour.
- Tout est loggé (audit a posteriori).
- L'écouteur ne modifie rien au boot d'autrui : une unité de plus, désactivable par un simple
  `systemctl disable rescue-http` (rollback du chantier = 1 commande + restauration WifiPage.qml backup).

## 6. Déploiement (chaque étape avec GO, procédure éprouvée)

1. Fichiers dans `/rw_data/wifi/rescue/` (rw_data, pas de remount) : start.sh, www/cgi-bin/rescue, rescue.log.
2. Unité `/etc/systemd/system/rescue-http.service` (modèle aa-btn : After=multi-user.target, Restart=always, UMask=0077)
   — remount rw / comme d'habitude, md5 checks.
3. WifiPage.qml : ajout onglet + vue Secours — backup daté, diff vérifié, md5, copie test-native.
4. Reboot, puis tests.

## 7. Tests (checklist)

1. **Clavier : simulation complète de TOUTES les touches** (lettres, chiffres, symboles, ⌫, espace,
   123, OK, retour) — exigence user, avant toute injection.
2. Chaque préréglage (16) depuis l'écran, avec vérification du résultat réel côté voiture.
3. Sécurité : scan du 8094 depuis le PC (doit échouer), netstat sur la voiture.
4. **Test décisif** : tuer volontairement le client wifi → l'onglet Secours doit rester 100 % fonctionnel.
5. Rollback complet : disable unité + restauration du backup WifiPage.qml.

## 8. Décisions restantes (user)

- Garder la commande libre (/exec) derrière double-confirmation, ou préréglages seuls ?
- Liste des 16 préréglages : convenance ? (visuel v3 remis, en attente verdict)

## 9. Recon faite / à compléter (voiture hors ligne le 21/12 ~19h30)

**Codé et prêt (voir §10).** Recon restante au retour de la voiture (1 commande SSH, lecture seule) :
1. `sed -n '18,45p' /etc/init.d/iptables-manager.sh` → chemins exacts des fichiers de règles (le CGI les découvre déjà en runtime sous /etc/default/iptables — vérifier)
2. `cat /rw_data/wifi/ap-up.sh` + `ap-down.sh` → confirmer que ap-on/ap-off peuvent les appeler tels quels
3. `ls -la /rw_data/wifi/ssh/` + mécanisme sshd → figer la séquence ssh-relance (v1 : discover unité)
4. format de `config.conf` / `ap.conf` (clés ssid=/psk=) → valider client-huawei et ap-defaut
5. `which timeout ping pgrep pkill mktemp cmp ip` → busybox applets utilisés par le CGI
6. test-native (run.sh) → test tactile réel du clavier complet sur la voiture avant injection

## 10. État du codage (21/12 soir — voiture hors ligne, RIEN d'injecté)

Fichiers prêts dans le scratchpad (`rescue/` + `WifiPage-secours.qml`) :

| Fichier | Destination au GO | Rôle |
|---|---|---|
| `rescue/rescue.cgi` | `/rw_data/wifi/rescue/rescue.cgi` (+copie www/cgi-bin/) | CGI : 16 préréglages, verdicts calculés, photos auto, exec, stop, status, history, logtail |
| `rescue/start.sh` | `/rw_data/wifi/rescue/start.sh` | lance busybox httpd sur 127.0.0.1:8094 |
| `rescue/rescue-http.service` | `/etc/systemd/system/` (remount rw /, modèle aa-btn) | unité systemd, Restart=always |
| `WifiPage-secours.qml` | `/app/share/AppHomeScreen/qml_eco3.0/HomeScreen/WifiPage.qml` (backup + md5, procédure éprouvée) | 6e onglet Secours complet |

Détails du QML codé (2 744 lignes au total, base = v1.2+symA déployée) :
- Onglets adaptatifs : largeur `min(220, tabRow.width/6)` — les 6 onglets tiennent quelle que soit la largeur d'écran
- Clavier : source unique `kbRows` partagée avec la boîte de connexion ; `secKey()` cible `secInput` (le clavier existant n'est PAS modifié dans sa logique)
- Console : ListView comme l'onglet Log, suivi bas automatique + puce « ↓ N nouvelles lignes » si lecture en cours
- Menu préréglage : panneau avec description + séquence + Lancer (cyan direct / orange-rouge = « Confirmer ? » 3 s pattern rollback) + Fermer — PAS de timer sur le panneau lui-même
- Exécuter se transforme en STOP pendant une action (op=stop → SIGTERM/SIGKILL côté CGI)
- Historique : panneau dans la zone morte, clic = rappel dans le champ, source rescue.log (persiste)
- Barre Reconnexion : client + AP + port ssh, élision JS côté QML
- Timers : statut 2 s (onglet ouvert), log 1 s (pendant action), confirmation 3 s

Tests effectués :
- Clavier : **95/95 en simulation** (toutes touches lettres + symboles + Maj sticky + ?123 + abc + espace + BKSP + champ vide + saisies réalistes + libellés) ; cross-check bash : les 66 touches testées sont présentes dans le QML source
- Structure QML : accolades 407/407, ids uniques, 16 préréglages QML ↔ 16 branches CGI
- CGI : syntaxe OK, `local` uniquement où busybox ash le supporte
- RESTE au retour voiture : test tactile réel via test-native (run.sh) — le test simulation valide la logique, pas le rendu

Séquence d'injection (chaque étape avec GO explicite, comme toujours) :
1. Recon §9 (lecture seule) + ajustements éventuels du CGI (chemins)
2. Test clavier tactile en test-native sur la voiture
3. Pousser rescue.cgi + start.sh + service → `systemctl enable --now rescue-http` → scan 8094 depuis le PC (doit échouer)
4. Tester chaque préréglage depuis l'écran, un par un, verdicts vérifiés
5. Backup WifiPage.qml daté → injection → md5 → reboot UI → validation photo
6. **Test décisif** : couper le wifi volontairement → l'onglet Secours reste 100 % fonctionnel
