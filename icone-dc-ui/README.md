# Ioniq 5 — icône charge DC UI (barre du haut)

Indicateur de puissance en charge rapide DC dans la barre du haut de
`AppHomeScreen` : « DC xxx kW » en dégradé orange/rouge **défilant**
(vague diagonale, bouclage sans saut), visible **uniquement pendant une
charge DC**.

![Icône charge DC (dégradé orange/rouge défilant)](visuel/icone_charge_dc.gif)

![Page complète (mockup)](visuel/icone_charge_dc.png)

## Comportement

- **Visibilité** : `BattMon.chgDC && BattMon.chargeValid && BattMon.chargeKw > 0`
  — rien à l'écran hors charge DC (pas de « 0 kW » au branchement).
- **Valeur live** : `Math.round(BattMon.chargeKw) + " kW"`, daemon batterie
  HTTP `127.0.0.1:8088` (`stats.charge_kw`), via le singleton `BattMon`
  (zéro polling supplémentaire).
- **Rendu** : « DC » en 32 px, valeur en 46 px (hauteur des chiffres de la
  date de la barre), même ligne de base (y = 59 sur une barre de 90 px).
- **Position** : centré entre la fin de la date (x = 1466) et le bord gauche
  de l'icône wifi (x = 1760), soit centre x = 1613 (`horizontalCenterOffset: 653`).
- **Animation** : axe de dégradé diagonal `(x0-tw+p, 22) → (x0+tw+p, 64)`,
  5 stops alternés `#FF9500` / `#E02A2A`, période = largeur du texte
  (rebouclage invisible) ; Timer QML 50 ms, phase +4 px par tick (20 fps),
  actif seulement quand l'indicateur est affiché.
- **Technique** : `Canvas` 2D (300x90) dans le calque `wifiStatusOverlay` de
  `main.qml` — un `Text` QML ne peut pas porter de dégradé et
  QtGraphicalEffects n'est pas prouvé à bord, alors que les Canvas dégradés
  sont déjà utilisés par la page Batterie (projet voisin).

## Fichiers

| Fichier | Rôle |
|---|---|
| `qml/HomeScreen/main.qml` | Version déployée (md5 `1ebdbbfd`) : calque icônes wifi d'état + indicateur DC |
| `qml/HomeScreen/main.qml.test-icone-dc` | Variante de test : indicateur affiché en permanence, valeur figée « 230 kW » |
| `qml/HomeScreen/main.qml.candidat-icons` | **Candidat v2 (md5 `783828f5`, non injecté)** : icônes wifi ancrées dynamiquement à gauche du groupe natif (B / bluetooth / LIVE) au lieu de la marge fixe 114 — corrige le chevauchement quand le bluetooth téléphone est actif |
| `visuel/icone_charge_dc.gif` | Aperçu animé (24 images, mêmes maths que le QML) |
| `visuel/icone_charge_dc.png` / `_zoom.png` | Mockups statiques (page + zoom barre) |
| `visuel/barre_statut_bluetooth_chevauchement.jpg` | Terrain 20/12 : chevauchement icône AP / rune B avec bluetooth actif (cause du candidat v2) |

Dépendance : le singleton `BattMon` du projet
[`tuile-batterie`](../tuile-batterie/qml/component/battmon/), déjà présent
à bord. Le `main.qml` déployé contient aussi le calque d'icônes wifi
d'état (chantier antérieur).

## Injection (résumé)

```
# push du fichier via pipe ssh (pas de sftp/scp à bord), puis :
cp /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/main.qml /rw_data/wifi/backup/<tag>
mount -o remount,rw /
cp /tmp/main.qml.dc-prod /app/share/AppHomeScreen/qml_eco3.0/HomeScreen/main.qml
sync
mount -o remount,ro /
kill -15 $(pidof AppHomeScreen)   # le superviseur relance l'UI
```

Rollback = recopier le backup + `kill -15`. Backups à bord :
`/rw_data/wifi/backup/` (`avant-dc-prod-final`, `avant-dc-retest`,
`avant-dc-prod`, `avant-dc-test-20261219`, `avant-icone-wifi-20261219`).

## État

- Version définitive déployée à bord (md5 `1ebdbbfd`), rendu validé à l'écran
  via la version de test.
- Reste : validation terrain lors d'une vraie session de charge DC
  (l'apparition suit `AppPHEVModel.fastChgSts` via `BattMon.chgDC`).

## Candidat v2 — ancrage dynamique des icônes wifi (20/12, non injecté)

Constat terrain (photo ci-dessous) : la marge `rightMargin: 114` des icônes
wifi avait été mesurée bluetooth éteint ; dès que l'IVI affiche ses icônes
bluetooth, le groupe natif (rune B, carré BT connecté, LIVE) grandit vers la
gauche et chevauche notre icône AP.

Le candidat `main.qml.candidat-icons` supprime la marge fixe : toutes les 3 s
(timer déjà existant du calque wifi), il mesure dans la barre native chargée
(`loader_4`, Loaders imbriqués traversés) le bord gauche de l'élément visible
le plus à gauche de la zone droite (horloge ~x985-1135 et date ~x1222-1466
exclus), et ancre les icônes wifi 7 px avant — l'écart LIVE↔B d'origine.
Échec de mesure ou barre non chargée → repli sur 114 (comportement actuel,
jamais pire). Le label DC suit : règle « milieu entre la date et l'icône
wifi » conservée.

![Barre de statut 20/12 — icône AP sur la rune B, bluetooth actif](visuel/barre_statut_bluetooth_chevauchement.jpg)
