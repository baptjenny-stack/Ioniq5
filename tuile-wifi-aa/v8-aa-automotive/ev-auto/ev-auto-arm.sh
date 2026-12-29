#!/bin/sh
# ev-auto-arm.sh v1.1 — garde EV (AA automotive, sensor 23) : ARMEMENT AUTO PERSISTANT.
# Le shim ev_aa_model.so vit dans AppProjection (RAM-only) : tout redemarrage
# d'AppProjection (head unit endormie, crash, reboot) le decharge. Cette garde
# re-arme le shim (arm.sh, injection a chaud sans restart) tant que l'opt-out
# persistant /rw_data/aa/ev/disabled n'existe pas, puis (re)lance le feeder SOC.
# OFF (switch tuile "AA automotive") : le pont cree disabled + desarme
# (NDG_REVERT=1) + tue le feeder -> la garde reste en veille sans re-armer.
# ON : le pont retire disabled + arme ; la garde prend le relais de toute facon.
# Le feeder (ev-soc-feed.sh) ecrit son pid (EV_SOC_PID) ; la garde le relance
# s'il est mort alors que le shim est vivant. Compteur d'echecs persistant
# (v1.1 : il n'etait plus reinitialise avant chaque tentative).
# Journal : auto-arm.log (observations + armements + echecs).
# Overridable pour bancs : EV_AA_DIR, EV_AUTO_DISABLED, EV_AUTO_LOG, EV_AUTO_CYCLE,
#   EV_AUTO_BACKOFF, EV_AUTO_INITIAL, EV_AUTO_ARMWAIT, EV_AUTO_ARM, EV_AUTO_FEED,
#   EV_AUTO_FIFO, EV_AUTO_FEEDPID.
set -u
DIR=${EV_AA_DIR:-/rw_data/aa/ev}
DIS=${EV_AUTO_DISABLED:-$DIR/disabled}
LOG=${EV_AUTO_LOG:-$DIR/auto-arm.log}
CYCLE=${EV_AUTO_CYCLE:-10}
BACKOFF=${EV_AUTO_BACKOFF:-30}
INITIAL=${EV_AUTO_INITIAL:-6}
ARMWAIT=${EV_AUTO_ARMWAIT:-40}
ARM=${EV_AUTO_ARM:-$DIR/modules/ev-model/arm.sh}
FEED=${EV_AUTO_FEED:-$DIR/ev-soc-feed.sh}
FIFO=${EV_AUTO_FIFO:-/tmp/ev_aa_model.cmd}
PIDF=${EV_AUTO_FEEDPID:-$DIR/soc-feed.pid}
L(){ echo "$(date -u '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG" 2>/dev/null; }
projpid(){ pidof AppProjection 2>/dev/null | tr ' ' '\n' | grep -v '^$' | head -n 1; }
armed(){ Q=$(projpid); [ -n "$Q" ] && grep -q ev_aa_model.so "/proc/$Q/maps" 2>/dev/null; }
feed_alive(){ P=$(cat "$PIDF" 2>/dev/null); [ -n "$P" ] && kill -0 "$P" 2>/dev/null; }
start_feed(){ setsid sh "$FEED" </dev/null >/dev/null 2>&1 & L "feeder lance"; }
L "=== garde EV demarree (cycle ${CYCLE}s backoff ${BACKOFF}s initial ${INITIAL}s)"
sleep "$INITIAL"   # court (6 s) : armer AVANT la session AA (annonce sensor 23 a la decouverte)
FAILS=0; WASOFF=0; OFFLOGGED=0
while :; do
  if [ -f "$DIS" ]; then
    WASOFF=1
    [ "$OFFLOGGED" != 1 ] && { L "opt-out present ($DIS) - garde en veille"; OFFLOGGED=1; }
    sleep "$CYCLE"; continue
  fi
  OFFLOGGED=0
  if [ "$WASOFF" = 1 ] && armed; then L "opt-out retire - garde reactive"; fi
  WASOFF=0
  if armed; then
    if [ -p "$FIFO" ] && ! feed_alive; then L "feeder mort, shim vivant - relance"; start_feed; fi
    FAILS=0
    sleep "$CYCLE"; continue
  fi
  Q=$(projpid)
  if [ -z "$Q" ]; then sleep "$CYCLE"; continue; fi
  L "AppProjection $Q non arme -> armement (wait ${ARMWAIT}s max)"
  EV_AA_CAR=${EV_AA_CAR:-ioniq5} EV_AA_CAPACITY_WH=${EV_AA_CAPACITY_WH:-72600} EV_AA_WAIT=$ARMWAIT sh "$ARM" >>"$LOG" 2>&1
  if armed; then
    L "ARME (pid $(projpid))"
    i=0; while [ $i -lt 15 ]; do [ -p "$FIFO" ] && break; sleep 2; i=$((i+1)); done
    if [ -p "$FIFO" ] && ! feed_alive; then start_feed; fi
    sleep "$CYCLE"; continue
  fi
  FAILS=$((FAILS+1)); L "echec armement #$FAILS - backoff ${BACKOFF}s"
  sleep "$BACKOFF"
done
