# Paquet de restauration des tuiles — Ioniq 5 Gen5W-L (30/12/2026)

Tout l'état embarqué du 30/12/2026 au matin : tuile batterie (v49), wifi/AA
(v9.1), Tetris (v42.8), les icônes de barre (v3), le blocage OTA,
l'auto-disclaimer, le daemon batterie, toute la pile AA, les logs et données
apprises. Pensé pour tout réinstaller facilement après un reset d'usine.

## Contenu de `restore-tuiles-20261230.tar.gz` (md5 `49f65572...`)

| Chemin dans l'archive | Contenu |
|---|---|
| `app/share/AppHomeScreen/qml_eco3.0/` | l'arbre QML complet du HomeScreen : `BatteriePage.qml` v49, `BatterieTile`/`BatterySwitch`/`battmon/`, `WifiPage.qml` v9.1, `TetrisGame.qml` + `TetrisPanel.qml` v42.8 + `component/TetrisTile.qml`, `main.qml` (calque icone-dc-ui v3 : icônes wifi dynamiques + icône DC) et **tous les backups `.avant-*`** |
| `app/share/AppHomeScreen/wifi/` | les icônes wifi/AP de la barre |
| `app/share/AppStandbyClock/qml_eco3.0/` | l'auto-disclaimer (`Screen_AppStandbyClock_Confirm.qml` patché + son backup) |
| `rw_data/battery/` | le daemon batterie (binaire + service), `daemon.log`, les sessions CSV, `stats/` (dont `preheat_model.tsv`, le modèle de preheat appris), `status.json` |
| `rw_data/wifi/` | le daemon wifi, `status.json`, la config (`wifi.txt`, `bssid_ap`), les logs |
| `rw_data/aa/` | la pile AA : `aa_relay`, `aa_spp_bridge_ap`, `bin/aa_btn_daemon`, `ev/` (le shim `ev_aa_model.so` v9 + `arrival.conf` + les scripts soc-feed/arm), les modules, tous les logs |
| `rw_data/scripts/` | `ota-block.sh` |
| `etc/systemd/system/` | les 10 services custom : `aa-boot`, `aa-btn`, `aa-ev-auto`, `aa-navfocus`, `aa-relais`, `aa-tbt-ready`, `aa-watch`, `battery-daemon`, `ota-block`, `ap-config.socket` + `ap-config@.service` — et `multi-user.target.wants/` (les liens d'activation) |

## Procédure après un reset d'usine

Prérequis : le wifi client reconnecté (ou l'AP), SSH root `-p 2222`, la clé ed25519.

1. Pousser l'archive (pas de sftp à bord, scp impossible — `ssh cat` uniquement) :
   `ssh -p 2222 -i CLE car@IP 'cat > /tmp/restore.tar.gz' < restore-tuiles-20261230.tar.gz`
2. Ouvrir la racine en écriture : `mount -o remount,rw /`
3. Extraire à la racine (chemins relatifs app/, rw_data/, etc./) :
   `cd / && tar -xzf /tmp/restore.tar.gz && sync`
4. Recharger systemd et laisser les liens d'activation faire leur œuvre :
   `systemctl daemon-reload`
5. Redémarrer : `reboot`
6. Contrôles après reboot : les services (`systemctl status battery-daemon aa-btn
   aa-ev-auto ota-block`), la tuile batterie, les icônes wifi dynamiques, le
   blocage OTA (`tail /log_data/AppUpgrade/fota/DMClient.log` doit dire
   « Currently Offline »), le disclaimer qui s'auto-accepte au boot.
7. Remettre en lecture seule : `mount -o remount,ro /`

Pièges connus : fichiers poussés = **LF** (le shell de bord refuse les CRLF —
toujours `tr -d '\r'` si le fichier vient de Windows) ; `kill $(pidof AppHomeScreen)`
pour relancer l'UI — JAMAIS `pkill -f AppHomeScreen` ; le mode ingénieur :
Paramètres → SW info → ~10 appuis → PIN `19480717`.

## Restauration partielle (par composant)

- **Tuile batterie** : `app/.../HomeScreen/BatteriePage.qml` + `component/`
  (BatterieTile, BatterySwitch, battmon/) + `rw_data/battery/` + `battery-daemon.service`.
- **Tuile wifi / AA** : `app/.../HomeScreen/WifiPage.qml` + `main.qml` (le calque) +
  `rw_data/wifi/` + `rw_data/aa/` + les services `aa-*` + `ap-config.*`.
- **Tetris** : `app/.../HomeScreen/TetrisGame.qml` + `TetrisPanel.qml` +
  `component/TetrisTile.qml` (le câblage = dans `QHMI_HomeScreenMain_Advanced.qml`
  — cf. le dépôt, `tuile-tetris/CABLAGE-TETRIS.txt`).
- **Auto-disclaimer** : `app/share/AppStandbyClock/qml_eco3.0/Screen_AppStandbyClock_Confirm.qml`.
- **Blocage OTA** : `rw_data/scripts/ota-block.sh` + `ota-block.service`.

## Empreintes clés (état du 30/12/2026 à bord)

- `BatteriePage.qml` v49 : `ea9e052d`
- `WifiPage.qml` v9.1 : `eda8eff5`
- `TetrisPanel.qml` v42.8 : `f4fc5a9d`
- `main.qml` (calque v3) : `e75e79a1`
- Archive complète : md5 `49f655729de11c0908ea59b439c6b864` (34 505 409 octets)
