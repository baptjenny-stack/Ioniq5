# v8 — retour au classique : boot AP+AA, client au bouton

## Décision

La fonction « priorité AP/client au démarrage » (v7 → v7.3) est **abandonnée** :
structurellement impossible sur ce firmware. Trois murs indépendants se lèvent
exactement au moment du boot, aucun n'est contournable côté utilisateur :

1. **Boot grace du supplicant OEM** — la pile wifi d'origine n'est pas prête
   ~5 s après le démarrage du daemon ; l'apply client échoue
   (`apply failed: client: waiting for the OEM supplicant (boot grace)`).
2. **Anti-flood de la box** — après les déconnexions répétées, le routeur
   rejette les associations (`CTRL-EVENT-ASSOC-REJECT status_code=1`).
3. **Filet interne du daemon** — après 3 échecs le daemon bascule seul en AP
   (`apply ok: AP running`), puis son watchdog retente le client, ce qui
   arrête l'AP relancé… ping-pong interne sans fin.

Le boot en mode client exige que 1-2-3 se synchronisent en quelques secondes
au moment le plus fragile ; le boot AP+AA n'a aucun partenaire externe à
joindre et tombe toujours d'accord avec lui-même.

## Comportement final (le classique, celui de la tuile d'origine)

- Au boot : le marqueur `/rw_data/aa/boot_aa` présent → `aa-on.sh --boot`
  → AP+AA+TBT complets (Ioniq5Kme, canal 36 — validé terrain).
- À la maison : le bouton **« Éteindre AP+AA »** → arrêt de la pile AA +
  **retrait du marqueur** (v8, `aa-stop-light.sh`) + mode client — le boot
  suivant suit le dernier usage.
- Sur la route : « Activer AP+AA » (recrée le marqueur).

## Fichiers

| Fichier | md5 | Rôle |
|---|---|---|
| `aa-boot.sh.stock` | e963e002 | aa-boot d'ORIGINE (le marqueur, rien d'autre) — état final à bord |
| `aa-boot.sh.v71` | c0b2d5df | la v7.1 (bootmode + essais + filet) |
| `aa-boot.sh.v73` | 91a17e24 | la v7.3 : preuve réelle d'association (ping passerelle) — le faux OK bloqué, journalisé |
| `aa-stop-light.sh.v8` | 44171753 | le retrait du marqueur à l'extinction AA (le boot suit le dernier usage) |
| `WifiPage.qml.v8.1` | 294c681c | la tuile : rangée AU DÉMARRAGE retirée (87 lignes), le reste intact |

## Banc

`banc/test_aa_boot_v73.sh` : 3 scénarios (faux OK bloqué → retry puis vrai OK ;
vrai OK direct ; jamais de lien → filet honnête). **11/11 PASS** sous WSL.

## Journal

Le récit complet des essais terrain (le ping-pong, les rejets de la box, les
2 bugs v7.0 trouvés par les tests user) : `JOURNAL-20261227.md`.
