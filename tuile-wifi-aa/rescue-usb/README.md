# Chantier « rescue USB » — chemin de secours hors-réseau (Ioniq 5, Gen5W)

## Le problème que ça règle
Toute notre panoplie de secours (SSH, console 8094, préréglages) arrive par le
réseau. Si le stack wifi meurt entier (daemon inclus : plus d'AP, plus de
client, plus de SSH), il ne restait que le reflash SCOURGE. Cette clé est le
chemin de la dernière chance : la voiture se soigne seule, hors réseau.

## Le mécanisme (trois pièces)
1. **La clé** (`contenu-cle/`) : le script `ioniq5-rescue.sh` (les remèdes),
   `IONIQ5-RESCUE/marker` (la signature), `configs-vitrine/` (les 4 configs
   connues-bonnes), `RAPPORT/` (la boîte noire), `LISEZ-MOI.txt`.
2. **Le crochet** (`crochet-voiture/`) : `rescue-usb-check.sh` (attend
   l'automont, vérifie le marqueur, exécute le script de la clé, journalise
   dans /rw_data/wifi/rescue-usb.log) + `rescue-usb.service` (oneshot,
   TimeoutStartSec=150 : ne peut jamais bloquer le boot).
3. **L'automonteur de la voiture** : monte les clés sous `/media/usb/<label>/`
   (confirmé par recon 22/12 : tmpfs /media, usb-automount.service actif,
   le daemon scrute lui-même /media/usb/*).

## Les remèdes embarqués (v1 — leçons des 21-22/12)
1. Bits exec perdus sur wifi_daemon / dropbearmulti → chmod +x
   (la panne du 22/12 matin).
2. Configs wifi corrompues → restauration de la vitrine, avec sauvegarde
   de l'ancien état en *.avant-rescue-<date>.
3. Stack figé → restart wifi-daemon + rescue-http.
4. Diagnostic complet déposé sur la clé (RAPPORT/) : logs, dmesg, services.

## État du chantier
- [x] Recon : point de montage (/media/usb/*/), automonteur, chemins daemon.
- [x] Kit clé écrit (script, marqueur, vitrine du 22/12 — md5 conformes,
      LISEZ-MOI, RAPPORT/).
- [x] Crochet écrit (unité + vérificateur) — PAS DÉPLOYÉ.
- [ ] **Déploiement (GO + test réel)** : copier rescue-usb-check.sh vers
      /rw_data/wifi/rescue/ (rw, pas de remount), l'unité vers
      /lib/systemd/system/ (fenêtre remount-rw, discipline du jour :
      sauvegarde, md5, vérification), systemctl enable, puis TEST :
      clé branchée + reboot, vérifier le rapport sur la clé et le log
      rescue-usb.log à bord. Simuler aussi le cas négatif (clé non marquée
      = boot inchangé).
- [ ] Clé physique : FAT32, copier le contenu de contenu-cle/ à la racine.

## Avertissements
- La vitrine du REPO est SANITISÉE (clés masquées) : les vrais configs vivent sur la clé
  physique RESCUE-I5 et sur la voiture. NE PAS reconstruire une clé depuis le repo.
- La clé physique contient les mots de passe wifi : c'est un badge, la garder
  sur soi. Le repo local les contient aussi (machine privée).
- Sans le fichier marker, rien ne s'exécute jamais — clé musique/CarPlay
  sans effet.
- Le script de la clé tourne avec les pleins pouvoirs : c'est le même niveau
  d'accès que la possession physique de la voiture.
- Limite : partition système corrompue → la clé ne suffit pas (reflash).

## Sanitisation repo public (22/12 soir)
Avant le premier push public du kit : les deux configs portant des secrets
(config.conf : ssid/psk/carplay_ssid/carplay_psk ; ap.conf : psk) ont été
retirées de l'historique git (filter-branch sur les 22 commits non poussés)
et remplacées par des stubs d'avertissement. Les vrais fichiers : la clé
physique RESCUE-I5 (vérifiée), la voiture, et l'archive privée locale.
Pour régénérer la vitrine après un changement de config validé : tirer les
4 fichiers frais de /rw_data/wifi/ et les copier DIRECTEMENT sur la clé
(sans passer par le repo public).
