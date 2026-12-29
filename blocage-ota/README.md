# Blocage OTA Hyundai — Ioniq 5 (head unit gen5w eco3.0)

Empêche les mises à jour OTA Hyundai de s'exécuter (elles effaceraient toutes
les modifications embarquées : tuile batterie, tuile Tetris, tuile wifi-AA...).

## Principe

Sur la variante Gen5W-L (eco3.0), l'OTA passe par le binaire
`/app/bin/AppDMClient` (lancé par `AppLauncher`, aucun service systemd).
Son interface D-Bus session `com.lge.hkmc.avn.upgrade.fota.fotaInterface`
(path `/com/lge/hkmc/avn/appfunc/AppDMClient`) expose :

- `setOFFlineMode(int32:1)` : passe le download manager en **mode offline** —
  plus de sondage ni de téléchargement d'OTA. **Préserve** Bluelink, modem,
  eCall/SOS et les mises à jour par clé USB.
- `GetOTAEnableStatus()` : ATTENTION, retourne le support OTA de la région
  (1 en Europe = OTA supporté d'usine), **pas** l'état offline.
- L'état réel se lit dans `/log_data/AppUpgrade/fota/DMClient.log`
  (`m_bOfflineMode : true` → « Currently Offline »).

## Installation

| Fichier | Destination | Rôle |
|---|---|---|
| `ota-block.sh` | `/rw_data/scripts/ota-block.sh` (755) | Watcher : un appel D-Bus toutes les 30 s (CPU négligeable) |
| `ota-block.service` | `/etc/systemd/system/ota-block.service` | Service systemd, activé au boot (Nice 19, restart auto) |

```sh
mount -o remount,rw /            # /app et /etc sont sur /, racine ro par défaut
# poser les deux fichiers (ssh 'cat >' — pas de sftp à bord, et LF obligatoire :
# le shell de bord refuse les CRLF — toujours 'tr -d "\r"' + 'sh -n' avant)
systemctl daemon-reload
systemctl enable --now ota-block.service
mount -o remount,ro /
```

Le script lit l'adresse du bus session dans l'environnement d'AppDMClient
(`/proc/<pid>/environ`) car le nom du socket change à chaque boot, et attend
que le process soit lancé avant d'agir : aucun souci d'ordonnancement au boot.

## État

- **Injecté et actif le 29/12/2026** : service `enabled`/`active`, preuve dans
  DMClient.log (`mode : 1 , m_bOfflineMode : true` → « Currently Offline », result 0).
- Rollback : `systemctl disable --now ota-block` + suppression des deux fichiers.
