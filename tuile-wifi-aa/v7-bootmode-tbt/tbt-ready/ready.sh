#!/bin/sh
# ready.sh v7.2 — TBT always-ready : garde de survie du recepteur nav (RAM-only).
# Le helper aa_nav.so vit dans AppProjection : si AppProjection redemarre,
# le helper disparait et TBT meurt silencieusement jusqu'au prochain boot.
# Cette garde re-arme le recepteur (tbt-btn.sh start) quand :
#   - AppProjection est vivant ET non arme, ET
#   - le fichier persistant /rw_data/aa/tbt-auto existe (opt-in TBT auto).
# v7.1 : l'opt-in est un FICHIER PERSISTANT (/rw_data/aa/tbt-auto) et plus la
# cle tmpfs AA_CLUSTER_TBT — la tmpfs est effacee a chaque boot, la garde
# n'aurait jamais arme TBT apres un boot sans AA (bug constate 27/12, boot
# client 10:41 : garde reveillee, jamais arme). L'arret deliberé TBT (bouton
# tuile) efface le fichier (tbt-btn.sh stop) ; le start le recree.
# v7.2 : TBT doit etre pret AU PLUS TOT, hors scope wifi, et avant que le
# telephone ne rejoigne une session AA :
#   - silence initial 180 s -> 10 s (le temps que tmpfs/unites s'installent) ;
#   - anti-course : tant qu'un aa-on.sh tourne (kick de boot OU appui bouton),
#     la garde n'injecte pas — aa-on.sh arme TBT lui-meme (tbt auto-arm) ;
#     elle attend la fin du kick puis prend le relais si besoin. C'etait le
#     vrai role du silence de 180 s, remplace par cette detection ;
#   - backoff d'echec 60 s -> 15 s (TBT doit gagner la course).
# Le chemin ARMEMENT reste hors scope wifi par construction : injection
# locale dans AppProjection + CANService/CAN, aucune dependance reseau.
# La garde journalise ses OBSERVATIONS (transitions arme/non-arme, changements
# de pid) pour le post-mortem.
# Overridable pour bancs : AA_TBT_MODDIR, AA_TBT_AUTO, AA_TBT_READY_INITIAL,
# AA_TBT_READY_CYCLE, AA_TBT_READY_BACKOFF.
set -u
MODDIR=${AA_TBT_MODDIR:-/rw_data/ndg/tooling/modules/aa-cluster-tbt}
AUTO=${AA_TBT_AUTO:-/rw_data/aa/tbt-auto}
LOG="$MODDIR/ready.log"
INIT=${AA_TBT_READY_INITIAL:-10}
CYCLE=${AA_TBT_READY_CYCLE:-5}
BACKOFF=${AA_TBT_READY_BACKOFF:-15}
log(){ echo "$(date -u 2>/dev/null) $*" >> "$LOG" 2>/dev/null; }
projpid(){ pidof AppProjection 2>/dev/null | tr ' ' '\n' | grep -v '^$' | head -n 1; }
armed(){ Q=$(projpid); [ -n "$Q" ] && grep -q aa_nav.so "/proc/$Q/maps" 2>/dev/null; }
optin(){ [ -f "$AUTO" ]; }
# un aa-on.sh tourne-t-il ? (kick de boot ou appui bouton) — scan /proc ;
# on exige un ARGUMENT exact de type chemin finissant par aa-on.sh (pas une
# sous-chaine d'une ligne de commande quelconque) ; variables dediees (Q/F)
# pour ne pas ecraser P du cycle principal.
aaon(){ for F in /proc/[0-9]*/cmdline; do tr '\0' '\n' < "$F" 2>/dev/null | grep -qE '^.*/aa-on\.sh$|^aa-on\.sh$' && return 0; done; return 1; }

log "garde TBT v7.2 demarree (silence initial ${INIT}s, cycle ${CYCLE}s, backoff ${BACKOFF}s, opt-in $AUTO)"
sleep "$INIT"
LASTP=""
WASARMED=0
LASTARMED=0
LASTKICK=0
while :; do
    sleep "$CYCLE"
    P=$(projpid)
    if [ -z "$P" ]; then
        if [ "$LASTP" != "" ]; then log "observation : AppProjection absent (etait pid ${LASTP})"; fi
        LASTP=""
        WASARMED=0
        continue
    fi
    A=0
    armed && A=1
    if [ "$A" != "$LASTARMED" ]; then
        if [ "$A" = "1" ]; then log "observation : arme (pid $P)"; else log "observation : NON arme (pid $P)"; fi
        LASTARMED=$A
    fi
    if [ "$A" = "1" ]; then
        WASARMED=1
        LASTP="$P"
        continue
    fi
    if aaon; then
        if [ "$LASTKICK" = "0" ]; then log "kick AA en cours (aa-on.sh actif) — la garde attend la fin du kick"; LASTKICK=1; fi
        LASTP="$P"
        continue
    fi
    LASTKICK=0
    if optin && [ "$P" = "$LASTP" ]; then
        log "re-armement : pid $P non arme, opt-in present (etait arme ${WASARMED})"
        sh "$MODDIR/tbt-btn.sh" start >/dev/null 2>&1
        if armed; then
            log "re-arme OK (pid $(projpid))"
            WASARMED=1
        else
            log "toujours non arme — prochain essai dans ${BACKOFF}s"
            sleep "$BACKOFF"
            P=$(projpid)
            LASTP="$P"
            continue
        fi
    fi
    LASTP="$P"
done
