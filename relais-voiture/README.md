# Relais voiture — tunnel SSH inverse (voiture -> PC maison)

> **État : HORS SERVICE** (désactivé à bord à la demande, essais prévus plus tard).
> L'infrastructure PC/box reste en place. Réactivation : voir plus bas.

## Architecture

```
Voiture --wifi client--> [réseau] --Internet--> Box:22222 --> PC:22 (sshd)
   |________________ tunnel inversé ssh -R 2200:127.0.0.1:2222 ____________|
Depuis le PC :  ssh -p 2200 car@127.0.0.1   →   la voiture, où qu'elle soit
```

- **À bord** : `dbclient` (client Dropbear, `/rw_data/aa/relais/dbclient`), clé privée
  ed25519 `car-relay-key.db` (jamais poussée ici), script `relais-car.sh` en boucle :
  d'abord le PC en LAN (`192.168.1.49:22`), puis en WAN (`<ip-publique>:22222` via la
  règle NAT/PAT de la box « relais-voiture » → PC:22).
- **Tunnel inverse** : `-R 2200:127.0.0.1:2222` — le PC voit le SSH de la voiture sur
  son propre port 2200 (loopback).
- **Keepalive voiture** : `-K 30` (dbclient) + commande distante Windows
  `ping -n 100000000 127.0.0.1 > nul` qui maintient la session ouverte indéfiniment.
- **Keepalive serveur (PC)** : `ClientAliveInterval 30` + `ClientAliveCountMax 3` dans
  sshd_config — purge une connexion moitié-morte en ~90 s (sinon elle bloque le port
  inverse 2 h et empêche la reconnexion — leçon du 28/12).
- **Service à bord** : `aa-relais.service` (systemd, Restart=always). Logs voiture :
  `/voicememo/relais/relais.log` (rotation 50 Ko × 2). Timeout par tentative réglable
  via `/rw_data/aa/relais/dbtimeout`.

## Côté PC (reconstruit le 28/12 après crash Windows)

- OpenSSH **portable** 10.4.0.0p1 (PowerShell/Win32-OpenSSH) dans
  `C:\Program Files\OpenSSH\OpenSSH-Win64` — le composant Windows optionnel ne
  s'installe pas chez moi (Windows Update refuse : « fichiers sources introuvables »).
- Compte local **cartunnel** : mot de passe aléatoire jamais affiché,
  `PasswordAuthentication no` **en tête** de `C:\ProgramData\ssh\sshd_config`
  (first-match : une directive en tête gagne sur tout le reste, y compris les blocs
  Match), pare-feu entrant `sshd-in` (22).
- Pièges résolus (chronologique) :
  1. sshd ne démarre pas (exit 1067, « no hostkeys available ») : clés d'hôte créées
     APRÈS `install-sshd.ps1` → ACL trop ouvertes →
     `FixHostFilePermissions.ps1 -Confirm:$false`.
  2. `authorized_keys` avec ACL restreinte (SYSTEM + utilisateur) → l'admin élevé
     s'exclut lui-même (Copy-Item refusé) → reprise par `takeown /a`, swap du dossier
     `.ssh`, propriétaire final = cartunnel (exigence du sshd Windows).
  3. **CRLF** : authorized_keys / PEM écrits par Python/Windows en mode texte →
     `\r\n` → sshd et ssh-keygen les refusent. Toujours écrire en binaire, LF pur.
  4. **CAUSE RACINE d'un rejet pubkey sans raison visible** : un compte local
     n'ayant JAMAIS ouvert de session n'a pas de profil Windows (pas d'entrée
     `ProfileList`) → sshd ne résout pas le répertoire home → la clé est rejetée
     « sans même lire authorized_keys ». Correctif : créer l'entrée
     `HKLM\...\ProfileList\<SID>` (ProfileImagePath + Flags=0).
- Diagnostic : `LogLevel DEBUG3` temporaire dans sshd_config + `sshd -t` (config) +
  le log `-E` du service (verrouillé en écriture seule par sshd → lire après
  `Stop-Service sshd`).

## Conversion clé Dropbear -> OpenSSH (ed25519)

Outil : `outils/ed25519-dropbear-convert.py` (détails des formats dans le fichier).

- Clé dropbear ed25519 = 83 octets : blob wire pubkey (51 o : `ssh-ed25519` + 32 o)
  puis **64 o = seed(32) || pub(32)**.
- La clé publique dérivée a été **vérifiée mathématiquement** (dérivation ed25519
  RFC 8032 en Python pur, impl testée sur le vecteur officiel) — attention au piège
  classique dans `xrecover` : multiplier par l'**inverse modulaire**, pas par la
  valeur.
- Sortie : PEM OpenSSH (armure `-----BEGIN OPENSSH PRIVATE KEY-----`, LF pur) +
  ligne authorized_keys.

## Leçon principale du 28/12 : le daemon wifi n'a pas de client DHCP

Le daemon wifi à bord fait de l'« addressing mono-propriétaire » **par conception**
(commentaire dans son source) : aucune DHCP, aucune ConnMan — il épingle
**toujours** l'IP statique de `config.conf` juste après l'association (le défaut
codé en dur = 192.168.1.228). Conséquences :

- Vider `static_ip=` dans la config **casse** l'application client (apply_static
  renvoie faux) → le WiFi tombe jusqu'à réapplication.
- `POST /client/join` (l'API utilisée par la tuile) accepte **ssid + psk + ip + gw +
  mask par appel** : le mécanisme par réseau existe déjà. Mais :
  - les boutons de réseaux enregistrés de la tuile repassent leur IP (elles
    ré-épinglent 192.168.1.228) ;
  - un join via l'onglet Réseaux **sans** ip conserve l'ancienne statique.
- Essai hotspot 4G/5G du 28/12 : l'association Redmi a réussi proprement
  (« apply ok: client mode: Redmi Note 8 Pro »), mais l'IP épinglée (maison) était
  étrangère au sous-réseau du hotspot → pas de NAT du téléphone → pas d'Internet →
  tunnel mort. Un join Redmi avec ip+gw explicites a bien été appliqué, puis écrasé
  par les taps suivants.
- **Recette pour un futur essai** : UN join du hotspot avec ip/gw/mask explicites,
  ne plus toucher aux boutons de la tuile ensuite ; vérifier si le téléphone NAT
  une IP épinglée sans bail DHCP (sinon : patch per-réseau du daemon, ou udhcpc à
  bord). L'isolation client du hotspot masque aussi le contact direct
  PC <-> voiture.

## Réactivation du tunnel

À bord (SSH, remount rw/ro autour) :

```sh
mount -o remount,rw /
systemctl enable --now aa-relais
mount -o remount,ro /
```

Vérifier : `systemctl is-active aa-relais`, puis côté PC `ss -ltn | grep 2200`, puis
`ssh -p 2200 car@127.0.0.1`.

## Fichiers

- `pc-setup2.ps1` — installation PC complète (élevée) : OpenSSH portable, service,
  pare-feu, compte cartunnel, authorized_keys, sshd_config.
- `outils/ed25519-dropbear-convert.py` — conversion de clé (voir les pièges en
  en-tête).
- `relais-car.sh` — copie du script à bord (l'IP publique de la box est masquée
  ici ; l'original vit à bord et dans les backups : `relais-car.sh.avant-*`).
