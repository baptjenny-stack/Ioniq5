# Ioniq 5 — tuile wifi + Android Auto sans fil (wifi-aa)

Le système wifi/AA complet **tel que déployé et qui fonctionne au quotidien** :
page wifi à l'écran (AP / client / CarPlay), daemon wifi, boot automatique en
AP + Android Auto sans fil, scripts de gestion, icônes d'état dans la barre
du haut.

## Version 1.4.6 (23/12, déployée à bord — versée depuis la voiture le 24/12)

- **AA 2 sens (v9)** : état réel de la pile AA (`GET /aa` sur le démon
  `aa_btn_daemon`), état visé par le dernier clic, drapeau de transition
  (`aaBusy`/`apTarget`) — hachurage du bouton pendant la bascule, libellé
  « Forcer AA » / « Arrêter AA » selon l'état réel.
- **Onglet Secours enrichi** : terminal local `127.0.0.1:8094`
  (`rescue.cgi`), préréglages + 4 slots personnalisés, confirmations 3 s.
- **Curseur positionnable + barre panoramique (v1.4.6)** : retour de la
  v1.4.5 bis (perdue lors du déploiement v9), restaurée depuis le backup
  `WifiPage.qml.bak-ba93b329-20261223`.
- `WifiPage.qml` et `WifiButton.qml` ont été retirés de la voiture (md5
  vérifiés) et versés ici ; le reste du projet était déjà conforme.

## Version 1.2 finale (21/12)

- Page wifi en **deux colonnes à largeur égale** (onglet WiFi) : à gauche le
  client (WiFi / Réseau / Signal / SSH, statut, presets), à droite l'AP avec
  **SSID et PSK éditables à l'écran** (clavier AZERTY réutilisé) via l'endpoint
  `ap-config` (socket systemd `127.0.0.1:8093` → `daemon/ap-config.sh`).
- **TBT** : armement automatique au boot (dans `aa-on.sh --boot`, avant AA),
  bouton interrupteur avec pastille (vert clignotant lent = TBT actif, rouge
  fixe = OFF), poll de l'état toutes les 2 s, flash « TBT en cours ».
- **Watchdog AA v2.3** (`aa-watch.sh`) : reconnexion automatique d'AA sans fil
  après déconnexion, validée sur 5 cycles déconnexion/reconnexion.
- **Fix** : sous-menus Batterie / WiFi / Reboot inertes au 1er clic après boot
  (gate de visibilité) ; disposition 2 colonnes validée à l'écran.
- Itérations archivées dans [`versions/`](versions/) : `WifiPage_v1.1.qml`
  (page avant les 2 colonnes) et `WifiPage_v1.2.qml` (copie de la finale).

## Version 1.3 — entête inversé + onglet Secours (21/12 soir)

- **Entête inversé** (symétrie centrale) : boutons à gauche (× Quitter /
  Enregistrer les logs / Rollback Sbrigati / TBT), titre « WiFi » à droite.
- **6e onglet « Secours »** : terminal de secours local — pilote la voiture
  en root depuis l'écran de l'autoradio, **sans aucune liaison réseau**
  (écouteur loopback `127.0.0.1:8094`, jamais joignable depuis le wifi ni
  l'AP). 16 préréglages en 2 colonnes (Wi-Fi reset, Client HUAWEI, AP ON/OFF,
  SSH relance, Ping test, État réseau, Logs secours, Snapshot/Restaurer,
  AP → défaut, Unités → origine, Hotfix iptables, Reboot UI), menus
  déroulants avec description + séquence exacte, validation 2 appuis
  « Confirmer ? » 3 s (pattern rollback Sbrigati), console journal
  (`rescue.log`, survit aux reboots) avec verdicts **OK/ÉCHEC calculés**,
  **photo auto** avant toute action orange/rouge, clavier AZERTY réutilisé
  (source unique `kbRows`), historique rappelable (équivalent flèches ↑/↓),
  barre Reconnexion (IP client + AP + port SSH).
- **Test clavier** : 95/95 en simulation (toutes touches, Maj, ?123, abc,
  espace, retour arrière, champ vide) + chargement validé par le harnais
  `test-native` (même signature que la v1.2 en production).
- **Première utilisation réelle** le 21/12 soir : « SSH relance » utilisé
  depuis l'écran pendant une coupure réseau — verdict OK.
- Implémentation : [`rescue/`](rescue/) — CGI (busybox httpd), unité systemd
  `rescue-http.service`, spec complète et journal de la soirée de déploiement.

## Limitations connues (constatées le 21/12)

- **Handler `/wlan` du daemon bloquant** : chaque POST `/wlan?on=…` fige le
  daemon mono-thread (bug binaire, reproductible à 100 %). Ne pas utiliser
  la bascule WiFi On/Off de la page ni forcer les préréglages Wi-Fi ON/OFF
  tant que le source du daemon n'est pas corrigé — les préréglages sont
  neutralisés en lecture seule côté CGI (verdict honnête).
- Après un arrêt brutal du daemon, une relance rapprochée peut laisser le
  port 8090 sans écoute (bind silencieusement raté, sockets TIME_WAIT) →
  récupération fiable : **reboot complet** (reset ou préréglage Reboot UI),
  jamais de boucle de restart.

## Architecture

- **Daemon wifi** (`/rw_data/wifi/wifi_daemon`, binaire `daemon/`) : applique
  les modes AP / client / CarPlay, expose l'état (`/rw_data/wifi/status.json`
  : `mode`, `ap_active`, `ip`, `ap_ssid`…) et l'API interne utilisée par la
  page et les scripts (`aa-http`).
- **Tuile + page écran** (`qml/`) : `WifiPage` (page complète, déployé dans
  `qml_eco3.0/HomeScreen/`), `WifiTile` / `WifiButton` / `WifiSwitch`
  (composants, déployés dans `qml_eco3.0/component/`). La page pilote le daemon
  (bascules AP / client / CarPlay). Restylage v6 (20/12) : clavier AZERTY,
  effet fenêtre (cartes semi-transparentes laissant voir le fond filaire
  `component/battmon/ioniq5_wire_bg.png`, partagé avec la tuile batterie),
  effet appuyé-relâché sur tous les boutons, bouton **Forcer AA**.
- **Bouton « Forcer AA »** (`daemon/aa_btn/`) : `aa_btn_daemon`, démon statique
  x86-64 à l'écoute de `127.0.0.1:8092`. Le bouton de la page envoie un POST
  `/aa` ; le démon lance `aa-on.sh` détaché (no-op si une session AA est déjà
  vivante), répond son état sur `GET /health`. Unité systemd `aa-btn.service`
  activée au boot. Source C incluse (`aa_btn_daemon.c`).
- **Android Auto sans fil** : au boot, `aa-boot.sh` (lancé par le service de
  boot) attend `/rw_data/aa` puis ne fait quelque chose **que si** le marqueur
  `/rw_data/aa/boot_aa` existe → `aa-on.sh --boot` : AP « IONIQ5 » 5 GHz
  (5745 MHz), vbtd dbus, relay/bridge/keepalive → AA/CarPlay sans fil
  opérationnel ~60 s après le démarrage. Sans marqueur : inerte.
  `aa-off.sh` repasse en mode client (bouton écran ou SSH).
  `aa-watch.sh` surveille la session ; `aa-status.sh` résume l'état ;
  `aa-ap-toggle.sh` arme/désarme le AA au boot ; `aa-profile-bt.sh` gère le
  profil Bluetooth ; `aa-fw-5277.sh` et `aa-tile-remove.sh` sont des
  utilitaires (port forward 5277, retrait d'une tuile).
- **Icônes de la barre du haut** : calque QML dans
  [`icone-dc-ui/qml/HomeScreen/main.qml`](../icone-dc-ui/qml/HomeScreen/main.qml)
  — icône AP quand `ap_active`, icône client quand le mode client a une IP
  valide.

## Fichiers (md5 vérifiés identiques à la voiture le 24/12)

Audit : chaque fichier déployable du dépôt a un md5 strictement égal à son
homologue déployé (QML wifi, daemon wifi, démon aa_btn, scripts AA, icônes,
et le `main.qml` du projet `icone-dc-ui`). Revérification complète du 24/12 :
`WifiPage.qml` (v1.4.6) et `WifiButton.qml` repris de la voiture, le reste
conforme. Les scripts AA existent
à bord en deux copies identiques : `/rw_data/aa/bin/` et `/rw_data/aa/aa/`.

| Fichier | Rôle | md5 (réf. déployée) |
|---|---|---|
| `qml/WifiPage.qml` | Page wifi v1.4.6 (2 colonnes, AP éditable, TBT, Forcer AA, AA 2 sens v9, onglet Secours) — déployé : `qml_eco3.0/HomeScreen/` | `ac5d4149` |
| `qml/RebootPage.qml` | Page Reboot (fix sous-menu inerte au 1er clic après boot) — déployé : `qml_eco3.0/HomeScreen/` | `944697ea` |
| `qml/WifiTile.qml` | Tuile de l'écran d'accueil — déployé : `qml_eco3.0/component/` | `9d380d36` |
| `qml/WifiButton.qml` | Composant bouton (effet appuyé-relâché, hachurage AA busy) — déployé : `qml_eco3.0/component/` | `287d1e4f` |
| `qml/WifiSwitch.qml` | Composant interrupteur — déployé : `qml_eco3.0/component/` | `d4194e14` |
| `daemon/wifi_daemon` | Daemon prod (AP / client / CarPlay) — déployé : `/rw_data/wifi/wifi_daemon` | `49746fa5` |
| `daemon/ap-config.sh` | Endpoint édition SSID/PSK de l'AP — déployé : `/rw_data/wifi/ap-config.sh` | `9fb85afe` |
| `daemon/ap-config.socket` | Socket systemd d'activation (127.0.0.1:8093) — déployée : `/etc/systemd/system/` | — |
| `daemon/ap-config@.service` | Service par connexion (filet de sauvetage systemd-run inclus) | — |
| `daemon/aa_btn/aa_btn_daemon` | Démon du bouton Forcer AA (POST `/aa` → `aa-on.sh`) — déployé : `/rw_data/aa/bin/aa_btn_daemon` | `bdc1b150` |
| `daemon/aa_btn/aa_btn_daemon.c` | Source C du démon (build statique x86-64) | — |
| `daemon/aa_btn/aa-btn.service` | Unité systemd (activée au boot) — déployée : `/etc/systemd/system/aa-btn.service` | — |
| `scripts/aa-boot.sh` | Entrée de boot : inerte sans marqueur `boot_aa`, sinon lance `aa-on --boot` | `c4850ca8` |
| `scripts/aa-on.sh` | Montée AP + AA (`--boot` au démarrage) + armement TBT | `0b48901b` |
| `scripts/aa-off.sh` | Arrêt AA + retour client | `0f5de889` |
| `scripts/aa-watch.sh` | Surveillance de session (watchdog v2.3 : reconnexions AA sans fil) | `9db7dae9` |
| `scripts/aa-status.sh` | Résumé d'état | `30be3dc4` |
| `scripts/aa-ap-toggle.sh` | Arme/désarme le AA au boot, statut listeners | `4d434993` |
| `scripts/aa-profile-bt.sh` | Gestion du profil Bluetooth | `4e908956` |
| `scripts/aa-fw-5277.sh` | Utilitaire port forward 5277 | `73088e58` |
| `scripts/aa-tile-remove.sh` | Retrait d'une tuile | `4747a7be` |
| `assets/wifi_icon_AP.png` | Icône AP (barre du haut, AP en service) | `52506ee1` |
| `assets/wifi_icon_n.png` | Icône client (barre du haut, client connecté) | `1c4587f4` |
| `versions/WifiPage_v1.1.qml` | Itération archivée (page avant les 2 colonnes) | `2afa3c55` |
| `versions/WifiPage_v1.2.qml` | Itération archivée (finale v1.2, avant v1.3 / v1.4.6) | `7a5b1dd6` |

## Notes

- Le couple `aa-ap-couple` (service systemd + script) a été **retiré** de la
  voiture : remplacé par le marqueur `boot_aa` + `aa-boot.sh` au démarrage.
  **Règle : ne plus supprimer `/rw_data/aa/boot_aa`** — l'utilisateur veut
  l'AP + AA à chaque démarrage.
- Pas de `wifi.txt` ni de `status.json` dans ce dépôt : la configuration
  (SSID, clés) reste sur la voiture.

## Visuels

Les deux états de l'icône dans la barre du haut et les icônes natives :

![États de l'icône wifi dans la barre (AP / client) et icônes natives](visuel/icone_wifi_etats.png)

Zooms individuels : [`visuel/icone_wifi_barre_AP.png`](visuel/icone_wifi_barre_AP.png)
(AP en service) et [`visuel/icone_wifi_barre_client.png`](visuel/icone_wifi_barre_client.png)
(client connecté). Règles d'affichage du calque : icône AP si `ap_active`,
icône client si mode client avec IP valide.

Photo réelle de la page v1.2 en production (onglet Réseaux, colonnes
client/AP à largeur égale) :
[`visuel/capture_v1.2_onglet_reseau.jpg`](visuel/capture_v1.2_onglet_reseau.jpg).

La genèse de l'onglet Secours (croquis utilisateur du 21/12) et le visuel
final conforme au code : [`rescue/visuel/`](rescue/visuel/).

## État

- Système validé au quotidien (AP+AA au boot, bascules écran, icônes barre).
- Icônes de barre complètes dans `assets/` (md5 identiques aux fichiers
  déployés `/app/share/AppHomeScreen/wifi/`, vérifiés le 20/12).
## 27/12 — Priorité navigation en dur + mode au démarrage + TBT always-ready

- **[navprio/](navprio/)** : priorité navigation NDG « en dur » (unité
  aa-navfocus + helper injecté à chaque boot, choix par chips dans la tuile,
  persistant) — déployé et validé à l'écran. Outils tactiles (protocole SiW
  décortiqué, injection impossible) dans `navprio/../outils-tactile/`.
- **[v7-bootmode-tbt/](v7-bootmode-tbt/)** : choix du mode wifi au démarrage
  (chips **Client / AP** dans la tuile, persistant, effet au prochain boot
  seulement, défaut client) + **TBT always-ready** (garde qui ré-arme le
  récepteur nav si AppProjection redémarre, opt-in persistant respectant
  l'arrêt volontaire) + filet AP de secours au boot si le daemon wifi meurt.
  v7.1 après tests terrain (vérification patiente du client, opt-in
  persistant). Déployé à bord, TBT armé (msg READY du module).
