#!/bin/sh
# aa-navfocus : priorite navigation NDG (AA_NAV_FOCUS) EN DUR sur la voiture,
# sans cle NDG. Injecte bin/ndg_aa_native.so dans AppProjection au boot (meme
# mecanique que le module aa-cluster-tbt pour aa_nav.so : ndg_inject, attente
# d'un pid stable, attente TracerPid=0 pour partager le ptrace avec les autres
# injecteurs NDG, copy-then-rename sur tmpfs exec-capable contre le SIGBUS),
# puis applique le choix memorise :
#   1. AA_NAV_FOCUS lu dans /tmp/.ndg_settings.conf (ce que le pont 8092 tient
#      a jour), sinon /rw_data/aa/navprio.conf (persistant), sinon 0 = usine.
#   2. != 0 -> "navfocus owner X" (lecture D-Bus read-only, meme appel que
#      navfocus-apply.sh NDG) puis "navfocus N" sur le FIFO /run/ndg_aa/cmd
#      (cree PAR LE HELPER lui-meme a son init — on attend son apparition).
# Boucle de garde : si AppProjection redemarre (l'app manager le fait une fois
# ~30-40 s apres le boot), re-injecte et re-applique. Boucle de veille 5 s.
# 0 reste appliquable a chaud : "navfocus 0" = la helper restaure les
# gestionnaires d'origine (retour usine sans redemarrer quoi que ce soit).
#
# Fichiers : log modules/aa-navfocus/arm.log — binaire requis :
#   /rw_data/ndg/tooling/bin/ndg_aa_native.so (44 Ko, deps libc seules).
# Unite systemd : aa-navfocus.service (After=multi-user.target).
set -u

MOD=/rw_data/ndg/tooling/modules/aa-navfocus
BIN=/rw_data/ndg/tooling/bin
L=$MOD/arm.log
CONF=/tmp/.ndg_settings.conf
PERSIST=/rw_data/aa/navprio.conf
CMD=/run/ndg_aa/cmd
PROC=/proc
STAGE_PARENT=""          # resolu au demarrage : /run ou /tmp (tmpfs exec)
APP=AppProjection

ts(){ date "+%Y-%m-%d %H:%M:%S"; }
mark(){ echo "$(ts) $*" >>"$L"; }

uptime_s(){ cut -d. -f1 /proc/uptime 2>/dev/null || echo 0; }

# --- pids / maps (fonctions surchargeables pour le banc PC) ------------------
nf_pids(){ pidof "$1" 2>/dev/null; }
nf_mapped(){ grep -q "$2" "$PROC/$1/maps" 2>/dev/null; }
nf_tracer(){ sed -n 's/^TracerPid:[[:space:]]*//p' "$PROC/$1/status" 2>/dev/null; }
nf_alive(){ kill -0 "$1" 2>/dev/null; }

# attente d'un pid stable (copie fidele de aa_stable_pid NDG, allegee :
# 8 s de stabilite, bornee)
nf_stable_pid(){
    _sn=$1; _ss=${2:-8}; _sm=${3:-60}; _sw=0; _sp=""; _sseen=0
    while :; do
        _p=$(nf_pids "$_sn" | cut -d' ' -f1)
        if [ -n "$_p" ]; then
            if [ "$_p" != "$_sp" ]; then
                [ -n "$_sp" ] && mark "pid-wait: $_sn pid $_sp -> $_p apres ${_sw}s"
                _sp=$_p; _sseen=$_sw
            fi
            if [ $((_sw - _sseen)) -ge "$_ss" ]; then
                mark "pid-wait: $_sn pid $_p stable (attendu ${_sw}s)"
                echo "$_p"; return 0
            fi
        else
            [ -n "$_sp" ] && mark "pid-wait: $_sn pid $_sp disparu apres ${_sw}s"
            _sp=""
        fi
        [ "$_sw" -ge "$_sm" ] && { mark "pid-wait: $_sn pas stable apres ${_sw}s"; [ -n "$_sp" ] && echo "$_sp"; return 1; }
        sleep 1; _sw=$((_sw+1))
    done
}

# injection d'un .so dans un pid (copie fidele de aa_inject_stable NDG :
# TracerPid!=0 -> un autre injecteur tient le ptrace, on attend notre tour ;
# echec -> re-resolution du pid, tries bornes)
nf_inject_stable(){
    _iso=$1; _im=${2:-90}; _imt=${3:-8}; _ia=0; _it0=$(uptime_s)
    _ib=${_iso##*/}
    _ij=$STG/ndg_inject
    while :; do
        _iel=$(( $(uptime_s) - _it0 )); _ileft=$((_im - _iel)); [ "$_ileft" -lt 1 ] && _ileft=1
        AA_IPID=$(nf_stable_pid "$APP" 8 "$_ileft"); _src=$?
        if [ -z "$AA_IPID" ]; then
            mark "inject: $APP pas en cours (apres ${_iel}s)"
        elif nf_mapped "$AA_IPID" "$_ib"; then
            return 0
        else
            _ia=$((_ia+1))
            _iw=0
            while [ "$_iw" -lt 20 ] && nf_alive "$AA_IPID" && [ "$(nf_tracer "$AA_IPID")" != "0" ]; do
                sleep 1; _iw=$((_iw+1))
            done
            mark "inject: essai $_ia/$_imt : $_ib -> $APP pid $AA_IPID"
            cp "$_iso" "$STG/so.ndgnew" 2>>"$L" || { mark "inject: copie stage impossible"; return 1; }
            mv -f "$STG/so.ndgnew" "$STG/$_ib" 2>>"$L"; chmod 644 "$STG/$_ib" 2>>"$L"
            # borne manuelle (timeout absent du busybox de bord) : 30 s
            "$_ij" "$AA_IPID" "$STG/$_ib" >>"$L" 2>&1 &
            _ipid=$!; _t=0
            while kill -0 "$_ipid" 2>/dev/null && [ "$_t" -lt 30 ]; do sleep 1; _t=$((_t+1)); done
            kill -9 "$_ipid" 2>/dev/null
            wait "$_ipid" 2>/dev/null
            sleep 1
            if nf_mapped "$AA_IPID" "$_ib"; then return 0; fi
            if nf_alive "$AA_IPID"; then
                mark "inject: essai $_ia echoue, pid $AA_IPID vivant"
            else
                mark "inject: essai $_ia : pid $AA_IPID parti ($APP redemarre ?) - on re-resout"
            fi
            [ "$_ia" -ge "$_imt" ] && { mark "inject: abandon apres $_ia essais"; return 1; }
        fi
        [ $(( $(uptime_s) - _it0 )) -ge "$_im" ] && { mark "inject: abandon apres ${_im}s ($_ia essais)"; return 1; }
        sleep 2
    done
}

# valeur du choix : conf NDG (tenue par le pont), sinon persistant, sinon 0
nf_read_choice(){
    _v=$(sed -n 's/^AA_NAV_FOCUS=\([0-3]\).*/\1/p' "$CONF" 2>/dev/null | head -n 1)
    [ -n "$_v" ] && { echo "$_v"; return; }
    _v=$(sed -n 's/^[[:space:]]*AA_NAV_FOCUS=\([0-3]\).*/\1/p' "$PERSIST" 2>/dev/null | head -n 1)
    [ -n "$_v" ] && { echo "$_v"; return; }
    echo 0
}

# bus session pour le seed owner (meme logique que _common.sh NDG, allegee)
nf_dbus_addr(){
    [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ] && { echo "$DBUS_SESSION_BUS_ADDRESS"; return; }
    for _f in /tmp/session_appmgr.env /tmp/session_appmgr; do
        [ -f "$_f" ] || continue
        if [ "$_f" = "/tmp/session_appmgr.env" ]; then
            _a=$(sed -n 's/^DBUS_SESSION_BUS_ADDRESS=//p' "$_f" 2>/dev/null | head -n 1)
        else
            _a=$(head -n 1 "$_f" 2>/dev/null)
        fi
        [ -n "$_a" ] && { echo "$_a"; return; }
    done
    for _pn in "$APP" AppHomeScreen AppSetup; do
        for _pid in $(nf_pids "$_pn" 2>/dev/null); do
            _a=$(tr '\0' '\n' < "$PROC/$_pid/environ" 2>/dev/null | sed -n 's/^DBUS_SESSION_BUS_ADDRESS=//p' | head -n 1)
            [ -n "$_a" ] && { echo "$_a"; return; }
        done
    done
    echo ""
}

# owner actuel du guidage : 30 voiture, 111 AA, 0 personne ; "" = inconnu
nf_owner(){
    _addr=$(nf_dbus_addr); [ -n "$_addr" ] || { mark "navfocus : bus session introuvable, pas de seed"; return 1; }
    DBUS_SESSION_BUS_ADDRESS="$_addr" dbus-send --session --print-reply --reply-timeout=2000 \
        --dest=com.lge.hyundai.avn.appmanager /Information \
        com.lge.avn.appmanager.info.ask_navi_route_guide_application 2>/dev/null |
        sed -n 's/.*int32 \([0-9][0-9]*\).*/\1/p' | head -n 1
}

# application via le FIFO (attend qu'il apparaisse : cree par le helper)
nf_apply(){
    _v=$1
    _w=0
    while [ ! -p "$CMD" ] && [ "$_w" -lt 15 ]; do sleep 1; _w=$((_w+1)); done
    [ -p "$CMD" ] || { mark "navfocus : FIFO $CMD absent apres ${_w}s"; return 1; }
    if [ "$_v" != "0" ]; then
        _o=$(nf_owner)
        [ -n "$_o" ] && { echo "navfocus owner $_o" > "$CMD" && mark "navfocus : owner $_o"; }
    fi
    echo "navfocus $_v" > "$CMD" && mark "navfocus : $_v applique"
}

# --- principal ---------------------------------------------------------------
mkdir -p "$MOD"
: >> "$L"
mark "== aa-navfocus demarre (pid $$) =="

[ -f "$BIN/ndg_aa_native.so" ] || { mark "REFUSED : $BIN/ndg_aa_native.so absent"; exit 3; }
[ -x "$BIN/ndg_inject" ] || { mark "REFUSED : $BIN/ndg_inject absent ou non executable"; exit 3; }

# stage : tmpfs exec-capable (l'USB et /rw_data peuvent etre noexec)
STAGE_PARENT=""
for c in /run /tmp; do
    fs=""; o=""
    while read -r _d mp t opts _r; do [ "$mp" = "$c" ] && { fs="$t"; o="$opts"; }; done < /proc/mounts
    [ "$fs" = tmpfs ] || { mark "stage : $c n'est pas tmpfs ($fs)"; continue; }
    case ",$o," in *,noexec,*) mark "stage : $c est noexec";; *) STAGE_PARENT="$c"; break;; esac
done
[ -n "$STAGE_PARENT" ] || { mark "REFUSED : aucun tmpfs exec-capable"; exit 4; }
STG="$STAGE_PARENT/.ndg_navfocus_bin"
mkdir -p "$STG"; chmod 755 "$STG"
cp "$BIN/ndg_inject" "$STG/ndg_inject.ndgnew" && mv -f "$STG/ndg_inject.ndgnew" "$STG/ndg_inject"
chmod 755 "$STG/ndg_inject"
command -v chsmack >/dev/null 2>&1 && chsmack -a '*' "$STG" "$STG/ndg_inject" >>"$L" 2>&1
# le .so est stage par nf_inject_stable (copy-then-rename) au moment de l'essai
SO="$BIN/ndg_aa_native.so"

PREV=""
APPLIED_PID=""
while :; do
    # dejas mappe chez un AppProjection vivant ?
    CUR=$(nf_pids "$APP" | cut -d' ' -f1)
    if [ -n "$CUR" ] && nf_mapped "$CUR" "ndg_aa_native.so"; then
        # appliquer le choix aussi ici (demarrage avec helper deja mappe par
        # un arm precedent, ou reprise apres un kill du script) — une seule
        # fois par pid, sinon on martelerait le FIFO
        PREV="$CUR"
        if [ "$CUR" != "$APPLIED_PID" ]; then
            APPLIED_PID="$CUR"
            CHOICE=$(nf_read_choice)
            if [ "$CHOICE" != "0" ]; then
                nf_apply "$CHOICE"
            else
                mark "navfocus : choix usine, rien a appliquer"
            fi
        fi
    else
        nf_inject_stable "$SO" 90 8
        case $? in
            0) CUR=$(nf_pids "$APP" | cut -d' ' -f1); PREV="$CUR"; APPLIED_PID="$CUR"
               mark "helper mappe dans $APP pid $CUR"
               CHOICE=$(nf_read_choice)
               if [ "$CHOICE" != "0" ]; then
                   nf_apply "$CHOICE"
               else
                   mark "navfocus : choix usine, rien a appliquer"
               fi
               ;;
            *) mark "helper NON mappe (on retentera au prochain cycle)"
               PREV="" ;;
        esac
    fi
    # veille : AppProjection a change -> re-injection au prochain tour
    sleep 5
    NOW=$(nf_pids "$APP" | cut -d' ' -f1)
    if [ -n "$PREV" ] && [ -n "$NOW" ] && [ "$PREV" != "$NOW" ]; then
        mark "$APP a change de pid ($PREV -> $NOW) : re-injection au prochain tour"
        PREV=""
    fi
done
