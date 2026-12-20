# Ioniq 5 — tuile wifi + Android Auto sans fil (wifi-aa)

Le système wifi/AA complet **tel que déployé et qui fonctionne au quotidien** :
page wifi à l'écran (AP / client / CarPlay), daemon wifi, boot automatique en
AP + Android Auto sans fil, scripts de gestion, icônes d'état dans la barre
du haut.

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
  valide ; le bloc source est archivé dans `reference/`.

## Fichiers (md5 vérifiés identiques à la voiture le 20/12)

Audit complet : les 18 fichiers déployables du dépôt ont un md5 strictement
égal à leur homologue déployé (QML wifi, daemon wifi, démon aa_btn, 9 scripts
AA, icônes, et le `main.qml` du projet `icone-dc-ui`). Les scripts AA existent
à bord en deux copies identiques : `/rw_data/aa/bin/` et `/rw_data/aa/aa/`.

| Fichier | Rôle | md5 (réf. déployée) |
|---|---|---|
| `qml/WifiPage.qml` | Page wifi v6 (AP / client / CarPlay, AZERTY, effet fenêtre, Forcer AA) — déployé : `qml_eco3.0/HomeScreen/` | `0cf4db36` |
| `qml/WifiTile.qml` | Tuile de l'écran d'accueil — déployé : `qml_eco3.0/component/` | `9d380d36` |
| `qml/WifiButton.qml` | Composant bouton (effet appuyé-relâché) — déployé : `qml_eco3.0/component/` | `ed8a3a8f` |
| `qml/WifiSwitch.qml` | Composant interrupteur — déployé : `qml_eco3.0/component/` | `d4194e14` |
| `daemon/wifi_daemon` | Daemon prod (AP / client / CarPlay) — déployé : `/rw_data/wifi/wifi_daemon` | `49746fa5` |
| `daemon/aa_btn/aa_btn_daemon` | Démon du bouton Forcer AA (POST `/aa` → `aa-on.sh`) — déployé : `/rw_data/aa/bin/aa_btn_daemon` | `bdc1b150` |
| `daemon/aa_btn/aa_btn_daemon.c` | Source C du démon (build statique x86-64) | — |
| `daemon/aa_btn/aa-btn.service` | Unité systemd (activée au boot) — déployée : `/etc/systemd/system/aa-btn.service` | — |
| `scripts/aa-boot.sh` | Entrée de boot : inerte sans marqueur `boot_aa`, sinon lance `aa-on --boot` | `c4850ca8` |
| `scripts/aa-on.sh` | Montée AP + AA (`--boot` au démarrage) | `34fb7994` |
| `scripts/aa-off.sh` | Arrêt AA + retour client | `0f5de889` |
| `scripts/aa-watch.sh` | Surveillance de session | `8fc5c738` |
| `scripts/aa-status.sh` | Résumé d'état | `30be3dc4` |
| `scripts/aa-ap-toggle.sh` | Arme/désarme le AA au boot, statut listeners | `4d434993` |
| `scripts/aa-profile-bt.sh` | Gestion du profil Bluetooth | `4e908956` |
| `scripts/aa-fw-5277.sh` | Utilitaire port forward 5277 | `73088e58` |
| `scripts/aa-tile-remove.sh` | Retrait d'une tuile | `4747a7be` |
| `assets/wifi_icon_AP.png` | Icône AP (barre du haut, AP en service) | `52506ee1` |
| `assets/wifi_icon_n.png` | Icône client (barre du haut, client connecté) | `1c4587f4` |
| `reference/overlay-barre-main.qml.txt` | Bloc calque icônes barre (inclus dans `main.qml`) | — |

## Notes

- Le couple `aa-ap-couple` (service systemd + script) a été **retiré** de la
  voiture : remplacé par le marqueur `boot_aa` + `aa-boot.sh` au démarrage.
  **Règle : ne plus supprimer `/rw_data/aa/boot_aa`** — l'utilisateur veut
  l'AP + AA à chaque démarrage.
- Pas de `wifi.txt` ni de `status.json` dans ce dépôt : la configuration
  (SSID, clés) reste sur la voiture.

## Visuels

Rendu de la page wifi v6 en mode jour (onglet WiFi : effet fenêtre, bouton
Forcer AA dans la carte Access Point, à gauche d'« Activer l'AP ») :

![Page wifi v6, mode jour](visuel/page_wifi_jour_v6.png)

Les deux états de l'icône dans la barre du haut et les icônes natives :

![États de l'icône wifi dans la barre (AP / client) et icônes natives](visuel/icone_wifi_etats.png)

Zooms individuels : [`visuel/icone_wifi_barre_AP.png`](visuel/icone_wifi_barre_AP.png)
(AP en service) et [`visuel/icone_wifi_barre_client.png`](visuel/icone_wifi_barre_client.png)
(client connecté). Règles d'affichage du calque : icône AP si `ap_active`,
icône client si mode client avec IP valide (bloc source dans `reference/`).

## État

- Système validé au quotidien (AP+AA au boot, bascules écran, icônes barre).
- Icônes de barre complètes dans `assets/` (md5 identiques aux fichiers
  déployés `/app/share/AppHomeScreen/wifi/`, vérifiés le 20/12).
