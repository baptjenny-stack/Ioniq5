#!/bin/sh
# ota-block v1 (29/12) — maintient AppDMClient en mode offline : Hyundai ne
# peut plus pousser d'OTA qui effacerait nos modifications (tuile batterie,
# tetris, wifi-AA). Preserve Bluelink, eCall/SOS et les mises a jour USB
# (l'offline ne touche que le download manager des OTA).
# Boucle : une commande D-Bus toutes les 30 s, CPU negligeable.
# Le bus session est lu dans l'environnement d'AppDMClient (son nom socket
# change a chaque boot) ; on attend qu'il soit lance avant d'agir.
D=com.lge.hkmc.avn.appfunc.AppDMClient
P=/com/lge/hkmc/avn/appfunc/AppDMClient
I=com.lge.hkmc.avn.upgrade.fota.fotaInterface

while :; do
    pid=$(pidof AppDMClient 2>/dev/null)
    if [ -n "$pid" ]; then
        addr=$(tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null \
               | grep ^DBUS_SESSION_BUS_ADDRESS= | cut -d= -f2-)
        if [ -n "$addr" ]; then
            DBUS_SESSION_BUS_ADDRESS="$addr" \
            dbus-send --session --type=method_call --print-reply \
                --dest="$D" "$P" "$I.setOFFlineMode" int32:1 >/dev/null 2>&1
        fi
    fi
    sleep 30
done
