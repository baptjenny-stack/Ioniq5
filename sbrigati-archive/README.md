# Archive sbrigati (fermeture du dossier, 23/12)

Contenu rapatrié de la voiture avant effacement (scan sensibilité : rien de
sensible — pas de VIN, clé, ni mot de passe ; le seul match du scan était un
faux positif, la méthode QML `requestMAPByTouchWidget`).

## sbrigati-voiture-20261223.tar.gz
- `sbrigati-avant-tier1-20261220/` (92 Ko) — la capture d'avant l'installation
  du 20/12 : AppLauncher.sh, QML HomeScreen/Widget, dlt.conf, md5-avant.txt,
  les pluginspec (CCSSportsWidget, DriverTalkWidget, NModeAwWidget…)
- `rollback-sbrigati-v2.sh` — l'outil de rollback (v2)
- `rollback-sbrigati-20261222.log` — le récit du rollback du 22/12

## sbrigati-fastboot-20261223.tar.gz
- `avant-rollback-sbrigati-20261222/` (184 Ko) — la capture avant-rollback,
  dont `plugins-sbrigati.tar.gz` (les plugins sbrigati tels qu'installés)
- `rollback.sh.v1-piege-20261222` — la version « piégée » du drama

## Ce qui reste sur la voiture (volontairement)
`/rw_data/fastboot-backup/` — le kit de sauvegarde boot du stage-1 (20/12,
PRÉ-sbrigati) : l'option de récupération profonde. Son marqueur `.complete`
est inerte depuis que la route `/rollback` a été retirée du daemon v4
(23/12) : l'outil reste joignable par SSH, le déclencheur d'interface est parti.
