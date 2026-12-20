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
- **Tuile + page écran** (`qml/`, installés à la racine de
  `qml_eco3.0/`) : `WifiTile` (tuile d'accueil), `WifiPage` (page complète),
  `WifiButton` / `WifiSwitch` (composants). La page pilote le daemon
  (bascules AP / client / CarPlay).
- **Android Auto sans fil** : au boot, le marqueur `/rw_data/aa/boot_aa`
  déclenche `aa-on.sh --boot` → AP « IONIQ5 » 5 GHz (5745 MHz), vbtd dbus,
  relay/bridge/keepalive → AA/CarPlay sans fil opérationnel ~60 s après le
  démarrage. `aa-off.sh` repasse en mode client (bouton écran ou SSH).
  `aa-watch.sh` surveille la session ; `aa-status.sh` résume l'état.
- **Icônes de la barre du haut** : calque QML dans
  [`icone-dc-ui/qml/HomeScreen/main.qml`](../icone-dc-ui/qml/HomeScreen/main.qml)
  — icône AP quand `ap_active`, icône client quand le mode client a une IP
  valide ; le bloc source est archivé dans `reference/`.

## Fichiers (md5 vérifiés identiques à la voiture le 19/12)

| Fichier | Rôle | md5 (réf. déployée) |
|---|---|---|
| `qml/WifiPage.qml` | Page wifi complète (AP / client / CarPlay) | `f6b0b4d4` |
| `qml/WifiTile.qml` | Tuile de l'écran d'accueil | `9d380d36` |
| `qml/WifiButton.qml` | Composant bouton | `a6287898` |
| `qml/WifiSwitch.qml` | Composant interrupteur | `62a4026a` |
| `daemon/wifi_daemon` | Daemon prod (AP / client / CarPlay) | `49746fa5` |
| `scripts/aa-on.sh` | Montée AP + AA (`--boot` au démarrage) | `34fb7994` |
| `scripts/aa-off.sh` | Arrêt AA + retour client | `0f5de889` |
| `scripts/aa-watch.sh` | Surveillance de session | `8fc5c738` |
| `scripts/aa-status.sh` | Résumé d'état | `30be3dc4` |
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

## État

- Système validé au quotidien (AP+AA au boot, bascules écran, icônes barre).
- Icônes de barre complètes dans `assets/` (md5 identiques aux fichiers
  déployés `/app/share/AppHomeScreen/wifi/`, vérifiés le 20/12).
