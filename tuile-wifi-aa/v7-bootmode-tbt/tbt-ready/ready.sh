#!/bin/sh
# ready.sh v7.1 — TBT always-ready : garde de survie du recepteur nav (RAM-only).
# Le helper aa_nav.so vit dans AppProjection : si AppProjection redemarre,
# le helper disparait et TBT meurt silencieusement jusqu'au prochain boot.
# Cette garde re-arme le recepteur (tbt-btn.sh start) quand :
#   - AppProjection est vivant ET non arme, ET
#   - le fichier persistant /rw_data/aa/tbt-auto existe (opt-in TBT auto).
# v7.1 : l'opt-in est un FICHIER PERSISTANT (/rw_data/aa/t-auto) et plus la
# cle tmpfs AA_CLUSTER_TBT — la tmpfs est effacee a chaque boot, la garde
# n'aurait jamais arme TBT apres un boot sans AA (bug constate 27/12, boot
# client 10:41 : garde reveillee, jamais arme). L'arret deliberé TBT (bouton
# tuile) efface le fichier (tbt-btn.sh stop) ; le start le recree.
# La garde journalise ses OBSERVATIONS (transitions arme/non-arme, changements
# de pid) pour le post-mortem.
# Silence initial (180 s par defaut) : laisse le kick de boot (aa-on.sh
# --boot -> tbt-btn.sh start) finir sans course d'injection.
# Overridable pour bancs : AA_TBT_MODDIR, AA_TBT_AUTO, AA_TBT_READY_INITIAL,
# AA_TBT_READY_CYCLE, AA_TBT_READY_BACKOFF.
set -u
MODDIR=${AA_TBT_MODDIR:-/rw_data/ndg/tooling/modules/aa-cluster-tbt}
AUTO=${AA_TBT_AUTO:-/rw_data/aa/tbt-auto}
LOG="$MODDIR/ready.log"
INIT=${AA_TBT_READY_INITIAL:-180}
CYCLE=${AA_TBT_READY_CYCLE:-5}
BACKOFF=${AA_TBT_READY_BACKOFF:-60}
log(){ echo "$(date -u 2>/dev/null) $*" >> "$LOG" 2>/dev/null; }
projpid(){ pidof AppProjection 2>/dev/null | tr ' ' '\n' | grep -v '^$' | head -n 1; }
armed(){ P=$(projpid); [ -n "$P" ] && grep -q aa_nav.so "/proc/$P/maps" 2>/dev/null; }
optin(){ [ -f "$AUTO" ]; }

log "garde TBT v7.1 demarree (silence initial ${INIT}s, cycle ${CYCLE}s, backoff ${BACKOFF}s, opt-in $AUTO)"
sleep "$INIT"
LASTP=""
WASARMED=0
LASTARMED=0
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
