#!/bin/sh
# tbt-btn.sh - v11 : bouton tuile "Cluster TBT" (start/stop/status)
# v11 : AA_TBT_HUD_LIST=1 dans settings_ensure/settings_clear — l'expérience HUD (distance
#       sur le tête haute, frame 0x63E) survit aux reboots (essai 21/12 : perdue au reboot).
# v10 : + tbt-watchdog.sh (chantier 2) lancé au start, tué au stop — AVANT le revert,
#       sinon un watchdog vivant relancerait le follower tant que le record est frais.
# Encapsule le trial NDG AA -> cluster valide le 21/12 (RECAP suite 27) :
#   start : opt-ins settings + mock canrx (3DH/NE, Ioniq 5) + touch daemon + arm.sh
#           + navi_mute.sh (AppNavi muette pendant l'affichage TBT, fix flicker boussole)
#   stop  : NDG_REVERT=1 arm.sh (follower stop -> clear cluster + disarm)
#           + NDG_REVERT=1 navi_mute.sh (slot AppNavi restauré) + nettoyage
#   status: 1 ligne JSON pour aa_btn_daemon (GET /tbt) -> la tuile
# Tout est RAM-only : un reboot remet la voiture d'origine.
MODDIR=$(cd "$(dirname "$0")" && pwd)
ARM="$MODDIR/arm.sh"
NMUTE="$MODDIR/navi_mute.sh"
CONF=/tmp/.ndg_settings.conf
MOCKPID=/tmp/.ndg_canrx_mock.pid
STATUS=/tmp/.ndg_aa_tbt_status
FOLLOWPID=/tmp/.ndg_cantx.follow.pid
WD="$MODDIR/tbt-watchdog.sh"
WDPID=/tmp/.ndg_tbt_watchdog.pid

settings_ensure() {
  [ -f "$CONF" ] || : > "$CONF"
  sed -i '/^AA_CLUSTER_TBT=/d; /^TRY_UNTESTED=/d; /^TRY_3D_CAN=/d; /^AA_NAVI_MUTE=/d; /^AA_TBT_HUD_LIST=/d; /^AA_PRECOND=/d' "$CONF"
  printf 'AA_CLUSTER_TBT=1\nTRY_UNTESTED=1\nTRY_3D_CAN=1\nAA_NAVI_MUTE=1\nAA_TBT_HUD_LIST=1\nAA_PRECOND=1\n' >> "$CONF"  # v7.2 : + AA_PRECOND=1 (preconditioning Maps auto, prouve 29/12)
}
settings_clear() {
  [ -f "$CONF" ] && sed -i '/^AA_CLUSTER_TBT=/d; /^TRY_UNTESTED=/d; /^TRY_3D_CAN=/d; /^AA_NAVI_MUTE=/d; /^AA_TBT_HUD_LIST=/d; /^AA_PRECOND=/d' "$CONF"
  return 0
}
carconf_ensure() {
  # famille de voiture pour navi_mute.sh : la VRAIE valeur MICOM (3D-High chez nous)
  G=$(cat /sys/module/micom/parameters/optCanDBGen 2>/dev/null)
  [ -n "$G" ] || return 0
  printf 'OPTCANDB=%s\n' "$G" > /tmp/.ndg_car.conf
  chmod 666 /tmp/.ndg_car.conf 2>/dev/null
  return 0
}
mock_start() {
  printf '{"CARFAM":"3DH","CARCODE":"NE","SOC":55.0,"SOC_OK":1,"AMB":8,"AMB_OK":1,"HEATW":0,"HEATW_OK":1}' > /tmp/.ndg_can.json
  printf '{"R":[[1,"4F1",8,10,10,50,"0000000000000000"],[1,"386",8,10,50,40,"0000000000000000"],[1,"394",8,10,50,40,"0000000000802000"],[1,"490",8,10,10,40,"0000100000000000"]]}' > /tmp/.ndg_canall.json
  if [ -f "$MOCKPID" ] && kill -0 "$(cat "$MOCKPID" 2>/dev/null)" 2>/dev/null; then return 0; fi
  ( while :; do touch /tmp/.ndg_can.json /tmp/.ndg_canall.json; sleep 0.4; done ) &
  echo $! > "$MOCKPID"
}
mock_stop() {
  [ -f "$MOCKPID" ] && kill "$(cat "$MOCKPID" 2>/dev/null)" 2>/dev/null
  rm -f "$MOCKPID" /tmp/.ndg_can.json /tmp/.ndg_canall.json /tmp/.ndg_car.conf
  return 0
}
follower_alive() {
  p=$(cat "$FOLLOWPID" 2>/dev/null)
  [ -n "$p" ] && kill -0 "$p" 2>/dev/null && { echo "$p"; return 0; }
  return 1
}
wd_alive() {
  p=$(cat "$WDPID" 2>/dev/null)
  [ -n "$p" ] && kill -0 "$p" 2>/dev/null && { echo "$p"; return 0; }
  return 1
}
shim_armed() {
  P=$(pidof AppProjection 2>/dev/null | head -n 1)
  [ -n "$P" ] && grep -q aa_nav.so "/proc/$P/maps" 2>/dev/null
}
json_escape() { tr -d '"\'; }

case "$1" in
  start)
    settings_ensure
    echo 1 > /rw_data/aa/tbt-auto 2>/dev/null   # v7.1 : opt-in TBT auto persistant (garde ready.sh)
    mock_start
    carconf_ensure
    sh "$ARM" >/tmp/tbt_btn_arm.log 2>&1
    rc=$?
    # navi_mute en arrière-plan : il attend AppNavi lui-même (10 s de stabilité),
    # ne doit jamais retarder l'armement TBT (avant la connexion AA)
    [ -f "$NMUTE" ] && ( sh "$NMUTE" start >/tmp/tbt_navimute.log 2>&1 & )
    # watchdog TBT (chantier 2) : clear auto si session half-open, relance si guidage frais
    [ -f "$WD" ] && ( sh "$WD" >/dev/null 2>&1 & )
    echo "$(date +%H:%M:%S) BTN START rc=$rc" >> /tmp/tbt_btn.log
    ;;
  stop)
    # tuer le watchdog d'abord : tant que le record est frais il relancerait le follower
    wp=$(cat "$WDPID" 2>/dev/null); [ -n "$wp" ] && kill "$wp" 2>/dev/null
    rm -f "$WDPID"
    NDG_REVERT=1 sh "$ARM" >/tmp/tbt_btn_arm.log 2>&1
    [ -f "$NMUTE" ] && NDG_REVERT=1 sh "$NMUTE" >/tmp/tbt_navimute.log 2>&1
    mock_stop
    settings_clear
    rm -f /rw_data/aa/tbt-auto   # v7.1 : arret deliberé -> la garde ne re-arme pas
    echo "TBT OFF (bouton tuile)" > "$STATUS"
    echo "$(date +%H:%M:%S) BTN STOP" >> /tmp/tbt_btn.log
    ;;
  status)
    F=0; F=$(follower_alive 2>/dev/null); F=${F:-0}
    A=0; shim_armed && A=1
    W=0; wd_alive >/dev/null 2>&1 && W=1
    M=$(tail -n 1 "$STATUS" 2>/dev/null | json_escape)
    printf '{"on":%s,"follower":%s,"armed":%s,"wd":%s,"msg":"%s"}\n' \
      "$([ "$F" != 0 ] && echo true || echo false)" "$F" \
      "$([ "$A" = 1 ] && echo true || echo false)" \
      "$([ "$W" = 1 ] && echo true || echo false)" "${M:-}"
    ;;
  *) echo "usage: $0 start|stop|status"; exit 2 ;;
esac
