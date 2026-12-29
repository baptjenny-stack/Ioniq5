# Auto-accept du disclaimer de boot — Ioniq 5 (head unit gen5w eco3.0)

L'écran d'accord sécurité affiché à chaque boot (l'écran horloge avec les
boutons Langue / « Accepter ») est auto-accepté au bout de ~1 seconde.

## Principe

L'écran est `/app/share/AppStandbyClock/qml_eco3.0/Screen_AppStandbyClock_Confirm.qml`
(appli `AppStandbyClock`, arbre qml_eco3.0 — celui du thème actif ; LF à bord).
Le bouton « Accepter » envoie `QML_Handler.qmlSendEvtKey(HMIEVENTS.
KEY_EVT_CONFIRMSCREEN_BUTTON_CONFIRM_CLICKED)` au handler C++.

Le patch ajoute un `Timer` (800 ms, répétitif) qui envoie exactement ce même
événement tant que l'écran vit : si le handler n'est pas prêt au premier tir,
le suivant passe ; dès l'acceptation l'écran se ferme et le timer est détruit
avec lui. Le bouton « Accepter » reste fonctionnel en secours. Aucun autre
changement — la sélection de profil (PIN, valet) n'est pas touchée.

Seul effet de bord : le bouton Langue de cet écran devient quasi inaccessible
(~0,8 s) — la langue se change dans les réglages normaux.

## Installation

```sh
mount -o remount,rw /
# backup daté, puis poser le fichier patché (ssh 'cat >', fichier LF)
cp -p Screen_AppStandbyClock_Confirm.qml Screen_AppStandbyClock_Confirm.qml.avant-<date>.qml
sync ; kill $(pidof AppStandbyClock)   # respawn par AppLauncher, QML relu
mount -o remount,ro /
```

Verdict réel au prochain boot (à chaud, l'appli relancée ne réaffiche pas
l'écran de confirmation — il n'apparaît qu'au boot).

## État

- **Injecté le 29/12/2026** : backup `.avant-autodiscl-20261229.qml`
  (md5 `969e5a57`, écran d'origine), version patchée md5 `67e81901`. L'appli
  charge le QML patché sans crash (relance à chaud vérifiée).
- Rollback : restaurer le `.avant-*` (remount rw), `kill $(pidof AppStandbyClock)`.
