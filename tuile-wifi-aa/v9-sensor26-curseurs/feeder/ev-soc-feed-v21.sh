#!/bin/sh
# ev-soc-feed v2: feeds the real SoC (battery_daemon status.json — cluster-validated,
# same value as the Batterie tile) into the ev_aa_model shim FIFO as `soc N`.
# The override is refreshed every 10 s so Maps gets a live SoC from a trusted
# source instead of CANService's 3DH decode (calibrated on IONIQ6/EV6: SOC=55
# while the Ioniq 5 2022 cluster shows 66). Exits when the shim unloads.
# v2: ecrit son pid dans EV_SOC_PID (par defaut /rw_data/aa/ev/soc-feed.pid)
# pour que la garde ev-auto-arm.sh puisse verifier qu'il est vivant et le
# relancer si besoin (le pidfile reste eventuellement stale apres exit: la
# garde teste kill -0, un pid mort = relance; self-healing).
# v2.1 (sensor 26): si /rw_data/aa/ev/arrival.conf existe ("C D"), applique
# `arrival C D` au FIFO au demarrage du feeder puis a chaque changement — le
# feeder etant relance par la garde a chaque re-arm du shim, la cible persistante
# est donc re-appliquee automatiquement apres chaque redemarrage d'AppProjection.
SJ=/rw_data/battery/status.json
CMD=${EV_AA_CMD:-/tmp/ev_aa_model.cmd}
ARR=${EV_ARRIVAL_CONF:-/rw_data/aa/ev/arrival.conf}
LOG=${EV_SOC_LOG:-/rw_data/aa/ev/soc-feed.log}
PIDF=${EV_SOC_PID:-/rw_data/aa/ev/soc-feed.pid}
echo $$ > "$PIDF" 2>/dev/null
L(){ echo "$(date +%H:%M:%S) $*" >> "$LOG" 2>/dev/null; }
L "=== ev-soc-feed start (pid $$) ==="
LASTARR=""
while :; do
  [ -p "$CMD" ] || { L "FIFO parti - stop"; exit 0; }
  P=$(pidof AppProjection | cut -d" " -f1)
  if [ -z "$P" ] || ! grep -q ev_aa_model "/proc/$P/maps" 2>/dev/null; then L "shim non charge - stop"; exit 0; fi
  # v2.1: cible d'arrivee persistante (arrival.conf = "C D", 0 0 = pas de cible)
  if [ -f "$ARR" ]; then
    AC=$(cut -d' ' -f1 "$ARR" | tr -dc '0-9')
    AD=$(cut -d' ' -f2 "$ARR" | tr -dc '0-9')
    if [ -n "$AC" ] && [ -n "$AD" ] && [ "$AC" -le 100 ] && [ "$AD" -le 100 ] \
       && [ "$AC" != "0" -o "$AD" != "0" ] && [ "$AC:$AD" != "$LASTARR" ]; then
      echo "arrival $AC $AD" > "$CMD" 2>/dev/null && { L "arrival $AC $AD"; LASTARR="$AC:$AD"; }
    fi
  fi
  if [ -f "$SJ" ] && grep -q '"soc_valid":true' "$SJ" 2>/dev/null; then
    V=$(sed -n 's/.*"soc_pct":\([0-9][0-9]*\).*/\1/p' "$SJ" | head -n 1)
    case "$V" in ''|*[!0-9]*) V="";; esac
    if [ -n "$V" ] && [ "$V" -ge 0 ] && [ "$V" -le 100 ]; then
      echo "soc $V" > "$CMD" 2>/dev/null && L "soc $V"
    fi
  fi
  sleep 10
done
