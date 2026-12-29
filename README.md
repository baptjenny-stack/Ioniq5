# Ioniq5

## Sous-projets écran (gen5w)

Tweaks de l'écran d'accueil Hyundai Ioniq 5 (HMC PRM/gen5,
`AppHomeScreen` / `qml_eco3.0`), un dossier par sous-projet.

| Dossier | Projet | Description |
|---|---|---|
| [`tuile-batterie/`](tuile-batterie/) | Tuile + page Batterie | Tuile d'accueil (température + puissance temps réel) et sous-menu Batterie : graphes T°/puissance, session, coût, preheat, trappe. Daemon `127.0.0.1:8088`. |
| [`tuile-wifi-aa/`](tuile-wifi-aa/) | Tuile wifi + Android Auto sans fil | Page wifi écran (AP / client / CarPlay), daemon wifi, boot automatique AP + AA, scripts de gestion, icônes d'état dans la barre du haut, **onglet Secours : terminal de secours local** (préréglages de réparation, console à verdicts, sans réseau). v9 : **% mini aux bornes + % visé destination réglables par curseurs** (sensor 26, Maps replanifie ses arrêts), AA automotive (modèle énergie + courbe sentis au téléphone), TBT always-ready. |
| [`icone-dc-ui/`](icone-dc-ui/) | Icône charge DC UI | Indicateur « DC xxx kW » dans la barre du haut, dégradé orange/rouge défilant, visible uniquement pendant une charge rapide DC. |
| [`tuile-tetris/`](tuile-tetris/) | Tuile Tetris | Jeu Tetris plein écran (duel écran splitté multipoint) ouvert depuis une tuile d'accueil ; v42.8 : bouton Quitter côté conducteur (accessible en mode 1 joueur). |
| [`blocage-ota/`](blocage-ota/) | Blocage OTA Hyundai | Watcher systemd qui maintient AppDMClient en mode offline (D-Bus session, toutes les 30 s) : plus d'OTA qui effacerait les mods ; Bluelink, eCall/SOS et maj USB préservés. |
| [`auto-disclaimer/`](auto-disclaimer/) | Auto-accept disclaimer | Écran d'accord du boot auto-accepté en ~1 s (timer QML sur Screen_AppStandbyClock_Confirm) ; bouton Accepter reste fonctionnel. |

Chaque dossier contient son `README.md` détaillé (comportement, fichiers,
injection, état). Les QML s'installent dans
`/app/share/AppHomeScreen/qml_eco3.0/` — voir `tuile-batterie/scripts/install.sh`
pour le rituel d'injection (test anti-écran-noir, md5, remount, relance UI).

## Bulletins techniques Hyundai (TSB) traduits en français — Ioniq 5 (NE1)

Contenu (branche `vibe/tsb-francais-*`) :
- `tsb-francais/` : 6 bulletins traduits en PDF (chaîne T9Q + campagnes liées TAF/9A1), sources `.md` et script de génération.

Bulletins (originaux NHTSA, anglais) :

| TSB | NHTSA | Sujet |
|---|---|---|
| 22-01-094H | 10228645 | T9Q original — Battery Conditioning (déc. 2022) |
| 23-01-017H | 10232202 | T9Q rév. 1 — VCU Event 935 (mars 2023) |
| 23-01-017H-1 | 10238395 | T9Q rév. 2 — version actuelle, BMS Event 1000 (juin 2023) |
| 23-01-039H | 10238394 | Campagne TAF — mise à jour VCU |
| 23-EV-002H | 10232201 | Fix mode Eco (VCU 4WD) |
| 23-01-067H-1 | 10244987 | Campagne 9A1 — VCU freinage régénératif |
